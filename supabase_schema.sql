-- ─────────────────────────────────────────────────────────────────────────────
-- SUPABASE SQL MIGRATION SCRIPT FOR GAME ARCADE (PERMISSIVE & READY TO USE)
-- ─────────────────────────────────────────────────────────────────────────────
-- Run this in your Supabase Project -> SQL Editor -> Run

-- 1. Create Profiles Table
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY,
    username TEXT NOT NULL DEFAULT 'Arcade Player',
    avatar TEXT NOT NULL DEFAULT '🌟',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS & Allow public read/write
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow public read access to profiles" ON public.profiles;
CREATE POLICY "Allow public read access to profiles" ON public.profiles FOR SELECT USING (true);

DROP POLICY IF EXISTS "Allow public write access to profiles" ON public.profiles;
CREATE POLICY "Allow public write access to profiles" ON public.profiles FOR ALL USING (true) WITH CHECK (true);


-- 2. Create 2048 High Scores Table
CREATE TABLE IF NOT EXISTS public.game_2048_scores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    username TEXT NOT NULL DEFAULT 'Arcade Player',
    score INT NOT NULL,
    max_tile INT NOT NULL DEFAULT 2048,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.game_2048_scores ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow public read access to 2048 scores" ON public.game_2048_scores;
CREATE POLICY "Allow public read access to 2048 scores" ON public.game_2048_scores FOR SELECT USING (true);

DROP POLICY IF EXISTS "Allow public insert to 2048 scores" ON public.game_2048_scores;
CREATE POLICY "Allow public insert to 2048 scores" ON public.game_2048_scores FOR INSERT WITH CHECK (true);


-- 3. Create Caro Matches Table
CREATE TABLE IF NOT EXISTS public.caro_matches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    username TEXT NOT NULL DEFAULT 'Arcade Player',
    mode TEXT NOT NULL, -- 'online' or 'pve'
    difficulty TEXT,    -- 'easy', 'medium', 'hard'
    winner TEXT NOT NULL, -- 'x', 'o', 'draw'
    total_moves INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.caro_matches ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow public read access to caro matches" ON public.caro_matches;
CREATE POLICY "Allow public read access to caro matches" ON public.caro_matches FOR SELECT USING (true);

DROP POLICY IF EXISTS "Allow public insert to caro matches" ON public.caro_matches;
CREATE POLICY "Allow public insert to caro matches" ON public.caro_matches FOR INSERT WITH CHECK (true);


-- 4. Create Sudoku Scores Table
CREATE TABLE IF NOT EXISTS public.sudoku_scores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    username TEXT NOT NULL DEFAULT 'Arcade Player',
    difficulty TEXT NOT NULL, -- 'easy', 'medium', 'hard'
    time_seconds INT NOT NULL,
    mistakes INT NOT NULL DEFAULT 0,
    score INT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.sudoku_scores ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow public read access to sudoku scores" ON public.sudoku_scores;
CREATE POLICY "Allow public read access to sudoku scores" ON public.sudoku_scores FOR SELECT USING (true);

DROP POLICY IF EXISTS "Allow public insert to sudoku scores" ON public.sudoku_scores;
CREATE POLICY "Allow public insert to sudoku scores" ON public.sudoku_scores FOR INSERT WITH CHECK (true);


-- 5. Seed initial leaderboard data if empty
INSERT INTO public.game_2048_scores (username, score, max_tile)
SELECT 'Master Alex', 16384, 2048
WHERE NOT EXISTS (SELECT 1 FROM public.game_2048_scores);

INSERT INTO public.game_2048_scores (username, score, max_tile)
VALUES 
    ('PixelChampion', 8192, 1024),
    ('LogicKnight', 4096, 512),
    ('ArcadePro', 2048, 256);

INSERT INTO public.caro_matches (username, mode, difficulty, winner, total_moves)
SELECT 'Grandmaster X', 'pve', 'hard', 'x', 24
WHERE NOT EXISTS (SELECT 1 FROM public.caro_matches);

INSERT INTO public.caro_matches (username, mode, difficulty, winner, total_moves)
VALUES 
    ('Grandmaster X', 'pve', 'hard', 'x', 18),
    ('Grandmaster X', 'pve', 'hard', 'x', 22),
    ('CyberTactics', 'pve', 'medium', 'x', 20);

INSERT INTO public.sudoku_scores (username, difficulty, time_seconds, mistakes, score)
SELECT 'LogicGenius', 'hard', 285, 0, 6860
WHERE NOT EXISTS (SELECT 1 FROM public.sudoku_scores);

INSERT INTO public.sudoku_scores (username, difficulty, time_seconds, mistakes, score)
VALUES 
    ('PuzzlePro', 'medium', 190, 1, 3940),
    ('GridMaster', 'easy', 115, 0, 2540);
