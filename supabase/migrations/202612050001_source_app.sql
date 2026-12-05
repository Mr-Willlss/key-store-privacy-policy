ALTER TABLE public.clipboard_entries
    ADD COLUMN IF NOT EXISTS source_app text;
