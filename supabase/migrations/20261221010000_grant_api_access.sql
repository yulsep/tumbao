-- New Supabase projects do not give the app access to new tables by default.
-- Grants say which actions each role may attempt; row level security then decides which rows.

-- Everyone (signed in or not) can read the agenda.
grant select on
  public.styles,
  public.venues,
  public.organizers,
  public.events,
  public.event_styles,
  public.event_teachers,
  public.occurrences
to anon, authenticated;

-- Signed-in users may attempt to write; the "Admins manage ..." policies only let admins through.
grant insert, update, delete on
  public.styles,
  public.venues,
  public.organizers,
  public.events,
  public.event_styles,
  public.event_teachers,
  public.occurrences
to authenticated;

-- Pilot measurement: phones add rows, only admins read them.
grant insert on public.usage_days to anon, authenticated;
grant select on public.usage_days to authenticated;

-- Policies call this function to check who is an admin.
grant execute on function public.is_admin() to authenticated;

-- `public.admins` gets no grants on purpose: it is never reachable through the API.
