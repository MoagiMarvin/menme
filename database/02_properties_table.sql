-- Properties table for short stay and long stay accommodations
CREATE TABLE properties (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  landlord_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  
  -- Basic property information
  title VARCHAR(255) NOT NULL,
  description TEXT,
  property_type VARCHAR(50) CHECK (property_type IN ('apartment', 'house', 'guest_house', 'bachelor', 'lodge', 'flat', 'holiday_home')) NOT NULL,
  stay_type VARCHAR(20) CHECK (stay_type IN ('short_stay', 'long_stay')) NOT NULL,
  
  -- Location details (from compound form)
  compound_id UUID, -- Reference to compound if part of a compound
  compound_name VARCHAR(255), -- Name of the compound/complex
  unit_number VARCHAR(50), -- Unit/apartment number within compound
  address TEXT NOT NULL, -- Full street address
  area VARCHAR(100) NOT NULL, -- Area/suburb (like Sandton, Rosebank, etc.)
  city VARCHAR(100) NOT NULL, -- City (like Johannesburg, Cape Town, etc.)
  province VARCHAR(100) NOT NULL, -- Province (like Gauteng, Western Cape, etc.)
  country VARCHAR(100) DEFAULT 'South Africa',
  postal_code VARCHAR(20),
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  
  -- Location search tags (for better discoverability)
  location_tags TEXT[], -- Array like ['sandton', 'city_center', 'near_mall', 'business_district']
  nearby_landmarks TEXT[], -- Array like ['Sandton City Mall', 'Gautrain Station', 'Nelson Mandela Square']
  
  -- Property details
  bedrooms INTEGER NOT NULL DEFAULT 1,
  bathrooms INTEGER NOT NULL DEFAULT 1,
  max_guests INTEGER NOT NULL DEFAULT 2,
  size_sqm INTEGER, -- Size in square meters
  
  -- Pricing
  price_per_night DECIMAL(10, 2), -- For short stay
  price_per_month DECIMAL(10, 2), -- For long stay
  currency VARCHAR(3) DEFAULT 'ZAR',
  security_deposit DECIMAL(10, 2) DEFAULT 0,
  cleaning_fee DECIMAL(10, 2) DEFAULT 0,
  
  -- Availability
  available_from DATE,
  available_until DATE,
  minimum_stay_nights INTEGER DEFAULT 1, -- For short stay
  maximum_stay_nights INTEGER, -- For short stay
  available_count INTEGER DEFAULT 1, -- How many units available
  
  -- Property features and amenities
  amenities TEXT[], -- Array of amenities like ['wifi', 'parking', 'kitchen', 'tv', 'pool']
  house_rules TEXT[], -- Array of rules like ['no_smoking', 'no_pets', 'quiet_hours']
  
  -- Media
  main_image_url TEXT,
  image_urls TEXT[], -- Array of image URLs
  virtual_tour_url TEXT,
  
  -- Status and verification
  status VARCHAR(20) CHECK (status IN ('draft', 'active', 'inactive', 'suspended')) DEFAULT 'draft',
  is_verified BOOLEAN DEFAULT false,
  verification_notes TEXT,
  
  -- Check-in/out details (for short stay)
  check_in_time TIME DEFAULT '15:00:00',
  check_out_time TIME DEFAULT '11:00:00',
  self_check_in BOOLEAN DEFAULT false,
  
  -- Utilities included (for long stay)
  utilities_included BOOLEAN DEFAULT false,
  utilities_details TEXT, -- What utilities are included
  
  -- Booking settings
  instant_book BOOLEAN DEFAULT false,
  requires_approval BOOLEAN DEFAULT true,
  
  -- Rating and reviews
  average_rating DECIMAL(3, 2) DEFAULT 0.0,
  total_reviews INTEGER DEFAULT 0,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  
  -- Constraints
  CONSTRAINT valid_pricing CHECK (
    (stay_type = 'short_stay' AND price_per_night > 0) OR
    (stay_type = 'long_stay' AND price_per_month > 0)
  )
);

-- Create updated_at trigger for properties table
CREATE TRIGGER update_properties_updated_at BEFORE UPDATE ON properties
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Enable Row Level Security (RLS)
ALTER TABLE properties ENABLE ROW LEVEL SECURITY;

-- Policy: Anyone can view active properties
CREATE POLICY "Anyone can view active properties" ON properties
    FOR SELECT USING (status = 'active');

-- Policy: Landlords can view their own properties (any status)
CREATE POLICY "Landlords can view own properties" ON properties
    FOR SELECT USING (auth.uid() = landlord_id);

-- Policy: Landlords can insert their own properties
CREATE POLICY "Landlords can insert own properties" ON properties
    FOR INSERT WITH CHECK (auth.uid() = landlord_id);

-- Policy: Landlords can update their own properties
CREATE POLICY "Landlords can update own properties" ON properties
    FOR UPDATE USING (auth.uid() = landlord_id);

-- Policy: Landlords can delete their own properties
CREATE POLICY "Landlords can delete own properties" ON properties
    FOR DELETE USING (auth.uid() = landlord_id);

-- Create indexes for better performance
CREATE INDEX idx_properties_landlord_id ON properties(landlord_id);
CREATE INDEX idx_properties_status ON properties(status);
CREATE INDEX idx_properties_stay_type ON properties(stay_type);
CREATE INDEX idx_properties_property_type ON properties(property_type);
CREATE INDEX idx_properties_city ON properties(city);
CREATE INDEX idx_properties_province ON properties(province);
CREATE INDEX idx_properties_price_night ON properties(price_per_night);
CREATE INDEX idx_properties_price_month ON properties(price_per_month);
CREATE INDEX idx_properties_available_from ON properties(available_from);
CREATE INDEX idx_properties_rating ON properties(average_rating);
CREATE INDEX idx_properties_location ON properties USING gist (point(longitude, latitude));

-- Function to update landlord's property count
CREATE OR REPLACE FUNCTION update_landlord_property_count()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE users SET total_properties = total_properties + 1 
        WHERE id = NEW.landlord_id;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE users SET total_properties = total_properties - 1 
        WHERE id = OLD.landlord_id;
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Trigger to update property count
CREATE TRIGGER update_property_count_trigger
    AFTER INSERT OR DELETE ON properties
    FOR EACH ROW EXECUTE FUNCTION update_landlord_property_count();