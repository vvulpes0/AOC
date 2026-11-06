> import Data.List (transpose, uncons, unsnoc)
> import Data.Map (Map)
> import Data.Set (Set)
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> type Piece     = [String]
> type Uncrusted = [String]
> type PuzzleRow = [String]
> type Puzzle    = [String]
> type Edge      =  String
> type EdgeQuad  = (Edge, Edge, Edge, Edge)

> main = do
>   input <- (Map.fromList . parse . lines) <$> getContents
>   putStr . show $ partA input
>   putStr "\t"
>   print $ partB input

> partA :: Map Integer Piece -> Integer
> partA = product . corners

> partB :: Map Integer Piece -> Int
> partB = length . filter (== '#') . concat . markMonster . orient . solve

> upright :: Map Integer Piece -> (Map Integer Piece, Piece)
> upright m = (m', arrange p)
>     where ((i,p):_) = Map.assocs . Map.restrictKeys m $ corners m
>           m' = Map.delete i m
>           edgemap = edges <$> cwedges <$> m'
>           others = Set.unions $ Map.elems edgemap
>           arrange p
>             | a `Set.member` others = arrange . map reverse $ transpose p
>             | b `Set.member` others = arrange $ map reverse p
>             | otherwise = p
>             where (a,b,_,_) = cwedges p

> solve :: Map Integer Piece -> Puzzle
> solve m = join . snd $ solve' m []
> solve' :: Map Integer Piece -> [Piece] -> (Map Integer Piece, [[Piece]])
> solve' m prev
>   | Map.null m = (m, [])
>   | otherwise  = (row :) <$> solve' m'' row
>   where (m', base) = maybe (upright m) (extendD m . snd) $ unsnoc prev
>         (m'', row) = apply 11 (uncurry extendL) (m', [base])

> extendD :: Map Integer Piece -> Piece -> (Map Integer Piece, Piece)
> extendD m p = case Set.toList attachers of
>                 [new] -> (m', glom (m Map.! new))
>                 _     -> error "no extendo down"
>     where (_, _, bottom, _) = cwedges p
>           edgemap = edges <$> cwedges <$> m
>           attachers = Map.keysSet $ Map.filter (bottom `Set.member`) edgemap
>           m' = Map.withoutKeys m attachers
>           glom p'
>             | reverse top == bottom = p'
>             |         top == bottom = map reverse p'
>             | otherwise             = glom . map reverse $ transpose p'
>             where (top, _, _, _) = cwedges p'

> extendL :: Map Integer Piece -> [Piece] -> (Map Integer Piece, [Piece])
> extendL m (p:ps) = case Set.toList attachers of
>                       [new] -> (m', glom (m Map.! new) : p : ps)
>                       _     -> (m, p : ps) -- error "no extendo left"
>     where (_, _, _, left) = cwedges p
>           edgemap = edges <$> cwedges <$> m
>           attachers = Map.keysSet $ Map.filter (left `Set.member`) edgemap
>           m' = Map.withoutKeys m attachers
>           glom p'
>             | reverse right == left = p'
>             |         right == left = glom $ reverse p'
>             | otherwise             = glom . map reverse $ transpose p'
>             where (_, right, _, _) = cwedges p'

> corners :: Map Integer Piece -> Set Integer
> corners input = Map.keysSet . Map.filter (== 4) $ Map.mapWithKey f edgemap
>     where edgemap = edges <$> cwedges <$> input
>           vset    = Set.unions . Map.elems
>           merge x y = vset x `Set.union` vset y
>           f k a = Set.size . Set.intersection a
>                 . uncurry merge $ Map.split k edgemap

> parse :: [String] -> [(Integer, Piece)]
> parse [] = []
> parse xs = (num, blob) : parse rest
>     where (header:blob, rest) = drop 1 <$> break null xs
>           ["Tile", numcolon] = words header
>           num = read $ init numcolon

> cwedges :: Piece -> EdgeQuad
> cwedges ss = ( head ss
>              , map last ss
>              , reverse $ last ss
>              , reverse $ map head ss )
> rotate, flip :: EdgeQuad -> EdgeQuad
> rotate (a, b, c, d) = (b, c, d, a)
> flip   (a, b, c, d) = (reverse a, reverse d, reverse c, reverse b)
> edges :: EdgeQuad -> Set Edge
> edges (a, b, c, d) = Set.fromList ([a,b,c,d] ++ map reverse [a,b,c,d])

> apply :: Int -> (a -> a) -> a -> a
> apply n f x
>   | n == 0    = x
>   | n == 1    = f x
>   | even n    = apply d (f . f) x
>   | otherwise = apply d (f . f) (f x)
>   where d = n `div` 2

> unedge :: Piece -> Uncrusted
> unedge = map (init . tail) . init . tail

> join :: [[Piece]] -> Puzzle
> join = concatMap joinRow . map (map unedge)
> joinRow :: [Piece] -> PuzzleRow
> joinRow ps = case unzip <$> traverse uncons ps of
>                Just (row, rest) -> concat row : joinRow rest
>                _                -> []

> orient :: Puzzle -> Puzzle
> orient p = head $ dropWhile (not . hasMonster) (rots ++ rots')
>     where rots  = take 4 . iterate (map reverse . transpose) $ p
>           rots' = take 4 . iterate (map reverse . transpose) $ reverse p

> monster :: (String, String, String)
> monster = ( "                  # "
>           , "#    ##    ##    ###"
>           , " #  #  #  #  #  #   " )

> hasMonster :: Puzzle -> Bool
> hasMonster (a:b:c:xs) = hasMonsterC (a,b,c) || hasMonster (b:c:xs)
> hasMonster _ = False

> hasMonsterC :: (String, String, String) -> Bool
> hasMonsterC (a, b, c)
>   | null a || null b || null c = False
>   | isMonsterC (a,b,c) = True
>   | otherwise = hasMonsterC (drop 1 a, drop 1 b, drop 1 c)

> isMonsterC :: (String, String, String) -> Bool
> isMonsterC (a@(ah:at@(_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_)),
>             b@(bh:bt@(_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_)),
>             c@(ch:ct@(_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_)))
>   | not . and $ zipWith f m1 a = False
>   | not . and $ zipWith f m2 b = False
>   | not . and $ zipWith f m3 c = False
>   | otherwise            = True
>   where (m1, m2, m3) = monster
>         f ' ' _ = True
>         f '#' x = x `elem` "#O"
> isMonsterC _ = False

> markMonster :: Puzzle -> Puzzle
> markMonster (a:b:c:xs) = a' : markMonster (b':c':xs)
>     where (a',b',c') = markMonsterRow (a, b, c)
> markMonster xs = xs

> markMonsterRow :: (String, String, String) -> (String, String, String)
> markMonsterRow (a@(_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_),
>                 b@(_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_),
>                 c@(_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_:_))
>     = (a':as', b':bs', c':cs')
>     where (m1, m2, m3) = monster
>           ((a':as), (b':bs), (c':cs))
>             | isMonsterC (a,b,c) = (mark m1 a, mark m2 b, mark m3 c)
>             | otherwise          = (a, b, c)
>           (as', bs', cs') = markMonsterRow (as, bs, cs)
>           mark m = zipWith f (m ++ cycle " ")
>           f ' ' = id
>           f '#' = const 'O'
> markMonsterRow (a, b, c) = (a, b, c)
