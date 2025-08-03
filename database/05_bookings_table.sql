-- Bookings table for both short_stay and long_stay reservations
CREATE TABLE bookings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  
  -- Foreign keys
  room_id UUID REFERENCES rooms(id) ON DELETE CASCADE NOT NULL,
  property_id UUID REFERENCES properties(id) ON DELETE CASCADE NOT NULL,
  compound_id UUID REFERENCES compounds(id) ON DELETE CASCADE NOT NULL,
  tenant_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  landlord_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  
  -- Booking details
  business_type VARCHAR(20) CHECK (business_type IN ('short_stay', 'long_stay')) NOT NULL,
  
  -- Guest information
  guest_name VARCHAR(255) NOT NULL,
  guest_email VARCHAR(255) NOT NULL,
  guest_phone VARCHAR(20),
  number_of_guests INTEGER DEFAULT 1,
  
  -- Booking dates
  check_in_date DATE NOT NULL,
  check_out_date DATE, -- NULL for long_stay (ongoing)
  booking_date TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  
  -- Pricing
  total_nights INTEGER, -- For short_stay
  nightly_rate DECIMAL(10, 2), -- For short_stay
  monthly_rate DECIMAL(10, 2), -- For long_stay
  total_amount DECIMAL(10, 2) NOT NULL,
  currency VARCHAR(3) DEFAULT 'ZAR',
  
  -- Payment information
  payment_status VARCHAR(20) CHECK (payment_status IN ('pending', 'paid', 'partial', 'refunded', 'failed')) DEFAULT 'pending',
  payment_method VARCHAR(50),
  payment_reference VARCHAR(255),
  paid_amount DECIMAL(10, 2) DEFAULT 0,
  
  -- Booking status
  status VARCHAR(20) CHECK (status IN ('pending', 'confirmed', 'checked_in', 'checked_out', 'cancelled', 'no_show')) DEFAULT 'pending',
  
  -- Special requests and notes
  special_requests TEXT,
  booking_notes TEXT,
  cancellation_reason TEXT,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  cancelled_at TIMESTAMP WITH TIME ZONE,
  checked_in_at TIMESTAMP WITH TIME ZONE,
  checked_out_at TIMESTAMP WITH TIME ZONE,
  
  -- Constraints
  CONSTRAINT valid_dates CHECK (
    (business_type = 'short_stay' AND check_out_date > check_in_date) OR
    (business_type = 'long_stay' AND check_out_date IS NULL)
  ),
  CONSTRAINT valid_payment CHECK (paid_amount <= total_amount)
);

-- Create updated_at trigger for bookings table
CREATE TRIGGER update_bookings_updated_at BEFORE UPDATE ON bookings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Enable Row Level Security (RLS)
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;

-- Policy: Tenants can view their own bookings
CREATE POLICY "Tenants can view own bookings" ON bookings
    FOR SELECT USING (auth.uid() = tenant_id);

-- Policy: Landlords can view bookings for their properties
CREATE POLICY "Landlords can view property bookings" ON bookings
    FOR SELECT USING (auth.uid() = landlord_id);

-- Policy: Tenants can insert their own bookings
CREATE POLICY "Tenants can insert own bookings" ON bookings
    FOR INSERT WITH CHECK (auth.uid() = tenant_id);

-- Policy: Both tenant and landlord can update booking status
CREATE POLICY "Tenant and landlord can update bookings" ON bookings
    FOR UPDATE USING (auth.uid() = tenant_id OR auth.uid() = landlord_id);

-- Create indexes for better performance
CREATE INDEX idx_bookings_room_id ON bookings(room_id);
CREATE INDEX idx_bookings_property_id ON bookings(property_id);
CREATE INDEX idx_bookings_compound_id ON bookings(compound_id);
CREATE INDEX idx_bookings_tenant_id ON bookings(tenant_id);
CREATE INDEX idx_bookings_landlord_id ON bookings(landlord_id);
CREATE INDEX idx_bookings_business_type ON bookings(business_type);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_payment_status ON bookings(payment_status);
CREATE INDEX idx_bookings_check_in_date ON bookings(check_in_date);
CREATE INDEX idx_bookings_check_out_date ON bookings(check_out_date);
CREATE INDEX idx_bookings_booking_date ON bookings(booking_date);

-- Function to update room availability when booking is confirmed/cancelled
CREATE OR REPLACE FUNCTION update_room_availability()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' AND NEW.status = 'confirmed' THEN
        -- Decrease available quantity when booking is confirmed
        UPDATE rooms SET available_quantity = available_quantity - 1 
        WHERE id = NEW.room_id AND available_quantity > 0;
        
    ELSIF TG_OP = 'UPDATE' THEN
        -- If booking status changed from confirmed to cancelled
        IF OLD.status = 'confirmed' AND NEW.status = 'cancelled' THEN
            UPDATE rooms SET available_quantity = available_quantity + 1 
            WHERE id = NEW.room_id;
        -- If booking status changed from pending to confirmed
        ELSIF OLD.status != 'confirmed' AND NEW.status = 'confirmed' THEN
            UPDATE rooms SET available_quantity = available_quantity - 1 
            WHERE id = NEW.room_id AND available_quantity > 0;
        END IF;
        
    ELSIF TG_OP = 'DELETE' AND OLD.status = 'confirmed' THEN
        -- Increase available quantity when confirmed booking is deleted
        UPDATE rooms SET available_quantity = available_quantity + 1 
        WHERE id = OLD.room_id;
    END IF;
    
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- Trigger to update room availability
CREATE TRIGGER update_room_availability_trigger
    AFTER INSERT OR UPDATE OR DELETE ON bookings
    FOR EACH ROW EXECUTE FUNCTION update_room_availability();

-- Function to update booking counts for rooms
CREATE OR REPLACE FUNCTION update_booking_counts()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE rooms SET total_bookings = total_bookings + 1 
        WHERE id = NEW.room_id;
        
        UPDATE users SET total_bookings = total_bookings + 1 
        WHERE id = NEW.tenant_id;
        
        RETURN NEW;
        
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE rooms SET total_bookings = total_bookings - 1 
        WHERE id = OLD.room_id;
        
        UPDATE users SET total_bookings = total_bookings - 1 
        WHERE id = OLD.tenant_id;
        
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Trigger to update booking counts
CREATE TRIGGER update_booking_counts_trigger
    AFTER INSERT OR DELETE ON bookings
    FOR EACH ROW EXECUTE FUNCTION update_booking_counts();