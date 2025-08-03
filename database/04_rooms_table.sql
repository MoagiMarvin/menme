-- Rooms table (individual rooms within properties - handles both short_stay and long_stay)
CREATE TABLE rooms (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  property_id UUID REFERENCES properties(id) ON DELETE CASCADE NOT NULL,
  compound_id UUID REFERENCES compounds(id) ON DELETE CASCADE NOT NULL,
  owner_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  
  -- Room basic info
  room_name VARCHAR(255) NOT NULL, -- From your form: propertyName or roomType
  description TEXT,
  
  -- Room type determines pricing model
  business_type VARCHAR(20) CHECK (business_type IN ('short_stay', 'long_stay')) NOT NULL,
  
  -- Quantity and availability
  total_quantity INTEGER NOT NULL DEFAULT 1, -- How many of this room type
  available_quantity INTEGER NOT NULL DEFAULT 1, -- How many currently available
  
  -- Pricing (different fields based on business_type)
  -- For long_stay: use monthly_price
  -- For short_stay: use nightly_price
  monthly_price DECIMAL(10, 2), -- For long_stay (R800-R3000/month)
  nightly_price DECIMAL(10, 2), -- For short_stay (R500-R8000/night)
  currency VARCHAR(3) DEFAULT 'ZAR',
  
  -- Room specifications
  max_guests INTEGER DEFAULT 2, -- For short_stay
  bedrooms INTEGER DEFAULT 1,
  bathrooms INTEGER DEFAULT 1,
  size_sqm INTEGER,
  
  -- Amenities and features
  amenities TEXT[], -- Array like ['wifi', 'ac', 'tv', 'kitchen', 'parking']
  
  -- Media
  images TEXT[], -- Array of image URLs
  
  -- Booking settings (for short_stay)
  minimum_stay_nights INTEGER DEFAULT 1,
  maximum_stay_nights INTEGER,
  check_in_time TIME DEFAULT '15:00:00',
  check_out_time TIME DEFAULT '11:00:00',
  instant_book BOOLEAN DEFAULT false,
  
  -- Long stay specific
  utilities_included BOOLEAN DEFAULT false, -- For long_stay
  utilities_details TEXT, -- What utilities are included
  lease_terms TEXT, -- Lease agreement terms
  
  -- Status and verification
  status VARCHAR(20) CHECK (status IN ('draft', 'active', 'inactive', 'suspended')) DEFAULT 'draft',
  is_verified BOOLEAN DEFAULT false,
  
  -- Rating and reviews
  average_rating DECIMAL(3, 2) DEFAULT 0.0,
  total_reviews INTEGER DEFAULT 0,
  total_bookings INTEGER DEFAULT 0,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  
  -- Constraints to ensure proper pricing based on business type
  CONSTRAINT valid_room_pricing CHECK (
    (business_type = 'short_stay' AND nightly_price > 0) OR
    (business_type = 'long_stay' AND monthly_price > 0)
  ),
  
  -- Ensure available quantity doesn't exceed total
  CONSTRAINT valid_quantity CHECK (available_quantity <= total_quantity)
);

-- Create updated_at trigger for rooms table
CREATE TRIGGER update_rooms_updated_at BEFORE UPDATE ON rooms
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Enable Row Level Security (RLS)
ALTER TABLE rooms ENABLE ROW LEVEL SECURITY;

-- Policy: Anyone can view active rooms
CREATE POLICY "Anyone can view active rooms" ON rooms
    FOR SELECT USING (status = 'active');

-- Policy: Owners can view their own rooms (any status)
CREATE POLICY "Owners can view own rooms" ON rooms
    FOR SELECT USING (auth.uid() = owner_id);

-- Policy: Owners can insert their own rooms
CREATE POLICY "Owners can insert own rooms" ON rooms
    FOR INSERT WITH CHECK (auth.uid() = owner_id);

-- Policy: Owners can update their own rooms
CREATE POLICY "Owners can update own rooms" ON rooms
    FOR UPDATE USING (auth.uid() = owner_id);

-- Policy: Owners can delete their own rooms
CREATE POLICY "Owners can delete own rooms" ON rooms
    FOR DELETE USING (auth.uid() = owner_id);

-- Create indexes for better performance
CREATE INDEX idx_rooms_property_id ON rooms(property_id);
CREATE INDEX idx_rooms_compound_id ON rooms(compound_id);
CREATE INDEX idx_rooms_owner_id ON rooms(owner_id);
CREATE INDEX idx_rooms_business_type ON rooms(business_type);
CREATE INDEX idx_rooms_status ON rooms(status);
CREATE INDEX idx_rooms_nightly_price ON rooms(nightly_price);
CREATE INDEX idx_rooms_monthly_price ON rooms(monthly_price);
CREATE INDEX idx_rooms_max_guests ON rooms(max_guests);
CREATE INDEX idx_rooms_available_quantity ON rooms(available_quantity);
CREATE INDEX idx_rooms_amenities ON rooms USING gin(amenities);
CREATE INDEX idx_rooms_rating ON rooms(average_rating);

-- Function to update property and compound room counts
CREATE OR REPLACE FUNCTION update_room_counts()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        -- Update property room count
        UPDATE properties SET 
            total_rooms = total_rooms + NEW.total_quantity,
            available_rooms = available_rooms + NEW.available_quantity
        WHERE id = NEW.property_id;
        
        -- Update compound room count (will be handled by compound trigger)
        RETURN NEW;
        
    ELSIF TG_OP = 'UPDATE' THEN
        -- Update property room count based on quantity changes
        UPDATE properties SET 
            total_rooms = total_rooms + (NEW.total_quantity - OLD.total_quantity),
            available_rooms = available_rooms + (NEW.available_quantity - OLD.available_quantity)
        WHERE id = NEW.property_id;
        
        RETURN NEW;
        
    ELSIF TG_OP = 'DELETE' THEN
        -- Update property room count
        UPDATE properties SET 
            total_rooms = total_rooms - OLD.total_quantity,
            available_rooms = available_rooms - OLD.available_quantity
        WHERE id = OLD.property_id;
        
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Trigger to update room counts
CREATE TRIGGER update_room_counts_trigger
    AFTER INSERT OR UPDATE OR DELETE ON rooms
    FOR EACH ROW EXECUTE FUNCTION update_room_counts();

-- Trigger to update compound room count
CREATE TRIGGER update_compound_room_count_trigger
    AFTER INSERT OR DELETE ON rooms
    FOR EACH ROW EXECUTE FUNCTION update_compound_counts();