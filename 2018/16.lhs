> import Data.Bits ((.&.), (.|.))
> import Data.IntMap (IntMap, (!), insert)
> import Data.IntSet (IntSet)
> import Data.List (foldl', isPrefixOf)
> import Data.Set (Set)
> import qualified Data.IntMap as IM
> import qualified Data.IntSet as IS
> import qualified Data.Set as Set

> type State = IntMap Int
> type Instruction = Int -> Int -> Int -> State -> State

> main = do
>   input <- getContents
>   putStr . show $ partA input
>   putStr "\t"
>   print $ partB input

> partA :: String -> Int
> partA = partA' . lines
> partA' :: [String] -> Int
> partA' (before:line:after:_:lines)
>   | "Before" `isPrefixOf` before
>     = let [_, a, b, c]  = map read $ words line
>           possibilities = filter (\f -> f a b c q0 == q1) instructions
>           rest = partA' lines
>       in if length possibilities >= 3 then 1 + rest else rest
>   | otherwise = 0
>   where q0 = mkstate . read . unwords . drop 1 $ words before
>         q1 = mkstate . read . unwords . drop 1 $ words after
> partA' _ = 0

> partB :: String -> Int
> partB input = foldl' (flip ($)) start prog ! 0
>   where (m, p)   = decode $ lines input
>         encoding = finalize m
>         prog     = map (\(i:a:b:c:_) -> (encoding!i) a b c) p
>         start    = IM.fromSet (const 0) $ IS.fromRange (0, 3)

> finalize :: IntMap IntSet -> IntMap Instruction
> finalize = finalize' IM.empty
> finalize' :: IntMap Instruction -> IntMap IntSet -> IntMap Instruction
> finalize' done open
>   | IM.null ready = done
>   | otherwise = finalize' done' ((`IS.difference` handled) <$> rest)
>   where (ready, rest) = IM.partition ((==1) . IS.size) open
>         done' = done `IM.union` (((instructions !!) . IS.findMin) <$> ready)
>         handled = IS.unions $ IM.elems ready

> decode :: [String] -> (IntMap IntSet, [[Int]])
> decode prog@(before:line:after:_:lines)
>   | "Before" `isPrefixOf` before
>     = let [i, a, b, c] = map read $ words line
>           possibilities = mkset $ filter ((\f -> f a b c q0 == q1) . snd) is
>           (ps, prog) = decode lines
>       in (IM.insertWith IS.intersection i possibilities ps, prog)
>   | otherwise = (allpossibilities, map (map read . words) $ drop 2 prog)
>   where is = zip [0..] instructions
>         q0 = mkstate . read . unwords . drop 1 $ words before
>         q1 = mkstate . read . unwords . drop 1 $ words after
>         mkset = IS.fromDistinctAscList . map fst
> decode _ = (allpossibilities, [])

> allpossibilities :: IntMap IntSet
> allpossibilities = IM.fromSet (const r) r
>   where r = IS.fromDistinctAscList [0..15]

> mkstate :: [Int] -> IntMap Int
> mkstate = IM.fromDistinctAscList . zip [0..]

> instructions :: [Instruction]
> instructions =
>   [ addr, addi
>   , mulr, muli
>   , banr, bani
>   , borr, bori
>   , setr, seti
>   , gtir, gtri, gtrr
>   , eqir, eqri, eqrr ]
> addr, addi :: Instruction
> addr a b c s = insert c (s!a + s!b) s
> addi a b c s = insert c (s!a + b) s
> mulr, muli :: Instruction
> mulr a b c s = insert c (s!a * s!b) s
> muli a b c s = insert c (s!a * b) s
> banr, bani :: Instruction
> banr a b c s = insert c (s!a .&. s!b) s
> bani a b c s = insert c (s!a .&. b) s
> borr, bori :: Instruction
> borr a b c s = insert c (s!a .|. s!b) s
> bori a b c s = insert c (s!a .|. b) s
> setr, seti :: Instruction
> setr a _ c s = insert c (s!a) s
> seti a _ c s = insert c a s
> gtir, gtri, gtrr :: Instruction
> gtir a b c s = insert c (fromEnum (a > s!b)) s
> gtri a b c s = insert c (fromEnum (s!a > b)) s
> gtrr a b c s = insert c (fromEnum (s!a > s!b)) s
> eqir, eqri, eqrr :: Instruction
> eqir a b c s = insert c (fromEnum (a == s!b)) s
> eqri a b c s = insert c (fromEnum (s!a == b)) s
> eqrr a b c s = insert c (fromEnum (s!a == s!b)) s
