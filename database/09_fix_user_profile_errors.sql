-- Fix user profile loading errors

-- 1. Update any existing 'landlord' users to 'owner'
UPDATE users SET user_type = 'owner' WHERE user_type = 'landlord';

-- 2. Make sure the constraint allows 'owner'
ALTER TABLE users DROP CONSTRAINT IF EXISTS users_user_type_check;
ALTER TABLE users ADD CONSTRAINT users_user_type_check 
CHECK (user_type IN ('tenant', 'owner'));

-- 3. Set default values for columns that might be null
UPDATE users SET 
  total_bookings = COALESCE(total_bookings, 0),
  total_properties = COALESCE(total_properties, 0),
  is_verified = COALESCE(is_verified, false),
  phone_verified = COALESCE(phone_verified, false),
  email_verified = COALESCE(email_verified, false)
WHERE total_bookings IS NULL 
   OR total_properties IS NULL 
   OR is_verified IS NULL 
   OR phone_verified IS NULL 
   OR email_verified IS NULL;

-- 4. Update the trigger to handle user_type properly
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();

CREATE OR REPLACE FUNCTION public.handle_new_user() 
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.users (id, email, full_name, phone, user_type)
  VALUES (
    NEW.id, 
    NEW.email, 
    COALESCE(NEW.raw_user_meta_data->>'full_name', 'User'),
    COALESCE(NEW.raw_user_meta_data->>'phone', NULL),
    COALESCE(NEW.raw_user_meta_data->>'user_type', 'tenant')::text
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- 5. Show current users for debugging
SELECT id, email, full_name, user_type, created_at 
FROM users 
ORDER BY created_at DESC 
LIMIT 10;