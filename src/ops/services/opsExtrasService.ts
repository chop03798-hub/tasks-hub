import { supabase } from '../lib/supabase';

type BlockersRow = {
  id: string;
  campaign_id: string;
  issue: string;
  severity: 'Critical' | 'High' | 'Medium';
  status: 'Active' | 'Resolved';
  reported_at: string;
  resolved_at: string | null;
  created_at: string;
  updated_at: string;
};

type InfluencerRow = {
  id: string;
  campaign_id: string;
  influencer_id: string | null;
  name: string;
  username: string | null;
  status: string;
  invitation_wave: number;
  visit_completed: boolean;
  coverage_received: boolean;
  coverage_link: string | null;
  qa_status: 'Pending' | 'Passed' | 'Failed';
  added_at: string;
  created_at: string;
  updated_at: string;
};

type ContactRow = {
  id: string;
  name: string;
  email: string | null;
  platform_handle: string | null;
  niche: string | null;
  follower_range: string | null;
  city: string | null;
  country: string | null;
  created_at: string;
  updated_at: string;
};

type CompanyRow = {
  id: string;
  name: string;
  type: 'Client' | 'Brand';
  country: string | null;
  city: string | null;
  created_at: string;
  updated_at: string;
};

type TemplateRow = {
  id: string;
  name: string;
  category: string;
  content_en: string;
  content_ar: string;
  created_at: string;
  updated_at: string;
};

export type { BlockersRow, InfluencerRow, ContactRow, CompanyRow, TemplateRow };

/* ── Blockers ─────────────────────────────────────────────────────────── */

export const blockersService = {
  async list(campaignId: string) {
    const { data } = await supabase
      .from('ops_blockers')
      .select('*')
      .eq('campaign_id', campaignId)
      .order('reported_at', { ascending: false });
    return (data || []) as BlockersRow[];
  },

  async create(campaignId: string, blocker: { issue: string; severity: string }) {
    const { data } = await supabase
      .from('ops_blockers')
      .insert({ campaign_id: campaignId, issue: blocker.issue, severity: blocker.severity })
      .select()
      .single();
    return data as BlockersRow | null;
  },

  async resolve(id: string) {
    const { data } = await supabase
      .from('ops_blockers')
      .update({ status: 'Resolved', resolved_at: new Date().toISOString() })
      .eq('id', id)
      .select()
      .single();
    return data as BlockersRow | null;
  },

  subscribe(campaignId: string, callback: (payload: any) => void) {
    const channel = supabase
      .channel(`blockers-${campaignId}`)
      .on('postgres_changes',
        { event: '*', schema: 'public', table: 'ops_blockers', filter: `campaign_id=eq.${campaignId}` },
        callback
      )
      .subscribe();
    return () => { supabase.removeChannel(channel); };
  },
};

/* ── Influencers ──────────────────────────────────────────────────────── */

export const influencersService = {
  async list(campaignId: string) {
    const { data } = await supabase
      .from('ops_influencers')
      .select('*')
      .eq('campaign_id', campaignId)
      .order('added_at', { ascending: false });
    return (data || []) as InfluencerRow[];
  },

  async create(campaignId: string, inf: {
    influencer_id?: string; name: string; username?: string; status?: string;
  }) {
    const { data } = await supabase
      .from('ops_influencers')
      .insert({
        campaign_id: campaignId,
        influencer_id: inf.influencer_id || null,
        name: inf.name,
        username: inf.username || null,
        status: inf.status || 'List Preparation',
      })
      .select()
      .single();
    return data as InfluencerRow | null;
  },

  async updateStatus(id: string, status: string) {
    const { data } = await supabase
      .from('ops_influencers')
      .update({ status, updated_at: new Date().toISOString() })
      .eq('id', id)
      .select()
      .single();
    return data as InfluencerRow | null;
  },

  async updateQA(id: string, qaStatus: 'Passed' | 'Failed') {
    const { data } = await supabase
      .from('ops_influencers')
      .update({ qa_status: qaStatus, updated_at: new Date().toISOString() })
      .eq('id', id)
      .select()
      .single();
    return data as InfluencerRow | null;
  },

  subscribe(campaignId: string, callback: (payload: any) => void) {
    const channel = supabase
      .channel(`influencers-${campaignId}`)
      .on('postgres_changes',
        { event: '*', schema: 'public', table: 'ops_influencers', filter: `campaign_id=eq.${campaignId}` },
        callback
      )
      .subscribe();
    return () => { supabase.removeChannel(channel); };
  },

  listPendingQA: async function () {
    const { data } = await supabase
      .from('ops_influencers')
      .select('*')
      .eq('coverage_received', true)
      .eq('qa_status', 'Pending')
      .order('added_at', { ascending: false });
    return (data || []) as InfluencerRow[];
  },

  subscribePendingQA(callback: (payload: any) => void) {
    const channel = supabase
      .channel('influencers-qa')
      .on('postgres_changes',
        { event: '*', schema: 'public', table: 'ops_influencers' },
        callback
      )
      .subscribe();
    return () => { supabase.removeChannel(channel); };
  },
};

/* ── Contacts (Community) ─────────────────────────────────────────────── */

export const contactsService = {
  async list() {
    const { data } = await supabase
      .from('ops_contacts')
      .select('*')
      .order('name', { ascending: true });
    return (data || []) as ContactRow[];
  },

  async create(contact: {
    name: string; email?: string; platform_handle?: string;
    niche?: string; follower_range?: string; city?: string; country?: string;
  }) {
    const { data } = await supabase
      .from('ops_contacts')
      .insert(contact)
      .select()
      .single();
    return data as ContactRow | null;
  },

  subscribe(callback: (payload: any) => void) {
    const channel = supabase
      .channel('contacts')
      .on('postgres_changes',
        { event: '*', schema: 'public', table: 'ops_contacts' },
        callback
      )
      .subscribe();
    return () => { supabase.removeChannel(channel); };
  },
};

/* ── Companies ────────────────────────────────────────────────────────── */

export const companiesService = {
  async list() {
    const { data } = await supabase
      .from('ops_companies')
      .select('*')
      .order('name', { ascending: true });
    return (data || []) as CompanyRow[];
  },

  async create(company: { name: string; type: 'Client' | 'Brand'; country?: string; city?: string }) {
    const { data } = await supabase
      .from('ops_companies')
      .insert(company)
      .select()
      .single();
    return data as CompanyRow | null;
  },
};

/* ── Templates ────────────────────────────────────────────────────────── */

export const templatesService = {
  async list() {
    const { data } = await supabase
      .from('ops_templates')
      .select('*')
      .order('created_at', { ascending: false });
    return (data || []) as TemplateRow[];
  },

  async create(template: {
    name: string; category: string; content_en: string; content_ar: string;
  }) {
    const { data } = await supabase
      .from('ops_templates')
      .insert(template)
      .select()
      .single();
    return data as TemplateRow | null;
  },

  async remove(id: string) {
    await supabase.from('ops_templates').delete().eq('id', id);
  },

  async bulkCreate(templates: Array<{
    name: string; category: string; content_en: string; content_ar: string;
  }>) {
    const { data } = await supabase
      .from('ops_templates')
      .insert(templates)
      .select();
    return (data || []) as TemplateRow[];
  },

  subscribe(callback: (payload: any) => void) {
    const channel = supabase
      .channel('templates')
      .on('postgres_changes',
        { event: '*', schema: 'public', table: 'ops_templates' },
        callback
      )
      .subscribe();
    return () => { supabase.removeChannel(channel); };
  },
};