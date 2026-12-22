import AsyncStorage from '@react-native-async-storage/async-storage';
import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.EXPO_PUBLIC_SUPABASE_URL;
const supabaseKey = process.env.EXPO_PUBLIC_SUPABASE_KEY;

if (!supabaseUrl || !supabaseKey) {
  throw new Error('Missing Supabase settings. Copy .env.example to .env.local and fill it in.');
}

// The only place that creates the Supabase client. Import it from `queries/` only.
export const supabase = createClient(supabaseUrl, supabaseKey, {
  auth: {
    // Keeps the admin session on the device; works on web and native.
    storage: AsyncStorage,
    autoRefreshToken: true,
    persistSession: true,
    detectSessionInUrl: false,
  },
});
