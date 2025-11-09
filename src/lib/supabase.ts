import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Missing Supabase environment variables');
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey);

export interface UserProfile {
  id: string;
  phone_number: string;
  full_name: string;
  kyc_status: 'pending' | 'verified' | 'rejected';
  kyc_document_url?: string;
  country_code: string;
  preferred_language: 'fr' | 'en';
  referral_code: string;
  referred_by?: string;
  created_at: string;
  updated_at: string;
}

export interface Wallet {
  id: string;
  user_id: string;
  balance: number;
  currency: 'XAF' | 'CDF' | 'AOA';
  status: 'active' | 'suspended' | 'closed';
  created_at: string;
  updated_at: string;
}

export interface Transaction {
  id: string;
  sender_id?: string;
  receiver_id?: string;
  amount: number;
  currency: string;
  type: 'send' | 'receive' | 'deposit' | 'withdrawal' | 'cashback';
  status: 'pending' | 'completed' | 'failed' | 'cancelled';
  operator?: 'orange_money' | 'mpesa' | 'airtel_money' | 'mtn_money' | 'moov_money' | 'unitel_money' | 'movicel_money' | 'cinetpay' | 'internal';
  transaction_ref?: string;
  commission: number;
  description?: string;
  metadata?: Record<string, unknown>;
  created_at: string;
  completed_at?: string;
}

export interface Agent {
  id: string;
  user_id: string;
  business_name: string;
  location: string;
  latitude?: number;
  longitude?: number;
  country_code: string;
  phone_number: string;
  qr_code: string;
  status: 'active' | 'inactive' | 'suspended';
  rating: number;
  created_at: string;
}
