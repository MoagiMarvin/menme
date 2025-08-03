-- Compounds table (buildings/complexes that contain properties)
CREATE TABLE compounds (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  owner_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  
  -- Basic compound information
  name VARCHAR(255) NOT NULL,
  description TEXT,
  
  -- Location details (exact structure from your compound model + area/suburb)
  street VARCHAR(255) NOT NULL,
  area VARCHAR(100) NOT NULL, -- Suburb/Area like 'Sandton', 'Rosebank', 'Soweto'
  city VARCHAR(100) NOT NULL, -- City like 'Johannesburg', 'Cape Town'
  province VARCHAR(100) NOT NULL, -- Province like 'Gauteng', 'Western Cape'
  postal_code VARCHAR(20),
  country VARCHAR(100) DEFAULT 'South Africa',
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  
  -- Compound features and search tags (from your existing system)
  amenities TEXT[], -- Array like ['wifi', 'parking', 'pool', 'gym', 'security']
  tags TEXT[], -- Array like ['student_friendly', 'business_district', 'transport_nearby']
  
  -- Media
  images TEXT[], -- Array of image URLs
  
  -- Status
  status VARCHAR(20) CHECK (status IN ('draft', 'active', 'inactive', 'suspended')) DEFAULT 'draft',
  is_verified BOOLEAN DEFAULT false,
  
  -- Counts (automatically updated by triggers)
  total_properties INTEGER DEFAULT 0,
  total_rooms INTEGER DEFAULT 0,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Create updated_at trigger for compounds table
CREATE TRIGGER update_compounds_updated_at BEFORE UPDATE ON compounds
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Enable Row Level Security (RLS)
ALTER TABLE compounds ENABLE ROW LEVEL SECURITY;

-- Policy: Anyone can view active compounds
CREATE POLICY "Anyone can view active compounds" ON compounds
    FOR SELECT USING (status = 'active');

-- Policy: Owners can view their own compounds (any status)
CREATE POLICY "Owners can view own compounds" ON compounds
    FOR SELECT USING (auth.uid() = owner_id);

-- Policy: Owners can insert their own compounds
CREATE POLICY "Owners can insert own compounds" ON compounds
    FOR INSERT WITH CHECK (auth.uid() = owner_id);

-- Policy: Owners can update their own compounds
CREATE POLICY "Owners can update own compounds" ON compounds
    FOR UPDATE USING (auth.uid() = owner_id);

-- Policy: Owners can delete their own compounds
CREATE POLICY "Owners can delete own compounds" ON compounds
    FOR DELETE USING (auth.uid() = owner_id);

-- Create indexes for better performance
CREATE INDEX idx_compounds_owner_id ON compounds(owner_id);
CREATE INDEX idx_compounds_status ON compounds(status);
CREATE INDEX idx_compounds_area ON compounds(area); -- Key for suburb/area searches
CREATE INDEX idx_compounds_city ON compounds(city);
CREATE INDEX idx_compounds_province ON compounds(province);
CREATE INDEX idx_compounds_tags ON compounds USING gin(tags);
CREATE INDEX idx_compounds_amenities ON compounds USING gin(amenities);
CREATE INDEX idx_compounds_location ON compounds USING gist (point(longitude, latitude));

-- Function to update compound counts when properties/rooms are added
CREATE OR REPLACE FUNCTION update_compound_counts()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF TG_TABLE_NAME = 'properties' THEN
            UPDATE compounds SET total_properties = total_properties + 1 
            WHERE id = NEW.compound_id;
        ELSIF TG_TABLE_NAME = 'rooms' THEN
            UPDATE compounds SET total_rooms = total_rooms + 1 
            WHERE id = (SELECT compound_id FROM properties WHERE id = NEW.property_id);
        END IF;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        IF TG_TABLE_NAME = 'properties' THEN
            UPDATE compounds SET total_properties = total_properties - 1 
            WHERE id = OLD.compound_id;
        ELSIF TG_TABLE_NAME = 'rooms' THEN
            UPDATE compounds SET total_rooms = total_rooms - 1 
            WHERE id = (SELECT compound_id FROM properties WHERE id = OLD.property_id);
        END IF;
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;