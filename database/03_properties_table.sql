-- Properties table (property types within compounds - matches your existing system)
CREATE TABLE properties (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  compound_id UUID REFERENCES compounds(id) ON DELETE CASCADE NOT NULL,
  owner_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  
  -- Property classification (from your compound_view_screen.dart)
  business_type VARCHAR(20) CHECK (business_type IN ('short_stay', 'long_stay')) NOT NULL,
  property_type VARCHAR(50) NOT NULL, -- 'Bachelor', 'Lodge', 'Guest House', 'Flat', 'Holiday Home', 'Single Room', 'Apartment', 'House'
  property_name VARCHAR(255) NOT NULL, -- User-defined name like 'City Bachelor Rooms', 'Mountain View Lodge'
  
  -- Property details
  description TEXT,
  
  -- Status and verification
  status VARCHAR(20) CHECK (status IN ('draft', 'active', 'inactive', 'suspended')) DEFAULT 'draft',
  is_verified BOOLEAN DEFAULT false,
  
  -- Counts (automatically updated by triggers)
  total_rooms INTEGER DEFAULT 0,
  available_rooms INTEGER DEFAULT 0,
  
  -- Media
  images TEXT[], -- Array of image URLs
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Create updated_at trigger for properties table
CREATE TRIGGER update_properties_updated_at BEFORE UPDATE ON properties
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Enable Row Level Security (RLS)
ALTER TABLE properties ENABLE ROW LEVEL SECURITY;

-- Policy: Anyone can view active properties
CREATE POLICY "Anyone can view active properties" ON properties
    FOR SELECT USING (status = 'active');

-- Policy: Owners can view their own properties (any status)
CREATE POLICY "Owners can view own properties" ON properties
    FOR SELECT USING (auth.uid() = owner_id);

-- Policy: Owners can insert their own properties
CREATE POLICY "Owners can insert own properties" ON properties
    FOR INSERT WITH CHECK (auth.uid() = owner_id);

-- Policy: Owners can update their own properties
CREATE POLICY "Owners can update own properties" ON properties
    FOR UPDATE USING (auth.uid() = owner_id);

-- Policy: Owners can delete their own properties
CREATE POLICY "Owners can delete own properties" ON properties
    FOR DELETE USING (auth.uid() = owner_id);

-- Create indexes for better performance
CREATE INDEX idx_properties_compound_id ON properties(compound_id);
CREATE INDEX idx_properties_owner_id ON properties(owner_id);
CREATE INDEX idx_properties_business_type ON properties(business_type);
CREATE INDEX idx_properties_property_type ON properties(property_type);
CREATE INDEX idx_properties_status ON properties(status);

-- Trigger to update compound property count
CREATE TRIGGER update_compound_property_count_trigger
    AFTER INSERT OR DELETE ON properties
    FOR EACH ROW EXECUTE FUNCTION update_compound_counts();