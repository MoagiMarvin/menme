-- Create missing user profiles for existing auth users
-- This fixes the "0 rows returned" error

-- Insert missing user profiles from auth.users
INSERT INTO public.users (id, email, full_name, user_type, total_bookings, total_properties, is_verified)
SELECT 
  au.id,
  au.email,
  COALESCE(au.raw_user_meta_data->>'full_name', SPLIT_PART(au.email, '@', 1), 'User') as full_name,
  COALESCE(au.raw_user_meta_data->>'user_type', 'tenant') as user_type,
  0 as total_bookings,
  0 as total_properties,
  false as is_verified
FROM auth.users au
LEFT JOIN public.users pu ON au.id = pu.id
WHERE pu.id IS NULL  -- Only insert users that don't exist in public.users
AND au.email IS NOT NULL;

-- Show the users that were created
SELECT 
  id, 
  email, 
  full_name, 
  user_type, 
  created_at 
FROM public.users 
ORDER BY created_at DESC;