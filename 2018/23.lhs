> import Data.List (maximumBy)
> import Data.Ord (comparing)
> import Data.Set (Set)
> import Data.Map (Map)
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> type Coord = (Integer, Integer, Integer)
> type Radius = Integer
> type Nanobot = (Coord, Radius)

Cube is back-southwest corner, lg2 of side-length
As in, if centered at (0,0,0) with positive size, the Coord is all-negative
side length is lg2 to enforce positive power-of-two sizes

> type Cube = (Coord, Integer)
> data Octree = Leaf Cube
>             | Branch
>               Octree Octree Octree Octree
>               Octree Octree Octree Octree

> main = do
>   bots <- parse <$> getContents
>   putStr . show $ partA bots
>   putStr "\t"
>   print $ partB bots

> partA :: [Nanobot] -> Int
> partA ns = length $ filter (inrange mr mc . fst) ns
>   where (mc, mr) = maximumBy (comparing snd) ns

> partB :: [Nanobot] -> Integer
> partB bots = Set.findMin . Set.map dist . snd
>            . search (0, Set.empty)
>            $ insert (bots, bbox bots) (negate $ length bots) empty
>   where dist c = let (x, y, z) = nearest c (0, 0, 0)
>                  in abs x + abs y + abs z

> search :: (Int, Set Cube) -> PQ ([Nanobot], Cube) Int -> (Int, Set Cube)
> search (bound, set) pq = case minViewWithPriority pq of
>       Just (((bots,cube), nsize), rest) -> go bots cube (-nsize) rest
>       _ -> (bound, set)
>   where go bots cube n rest
>           | snd cube == 0 && n > bound
>               = search (n, Set.singleton cube) rest
>           | snd cube == 0 && n == bound
>               = search (bound, Set.insert cube set) rest
>           | n < bound  = search (bound, set) rest
>           | otherwise = search (bound, set) $ foldr add rest subs
>           where subs    = explode cube
>                 add c m = insert (bs, c) (negate $ length bs) m
>                   where bs = touching c bots

> bbox :: [Nanobot] -> Cube
> bbox = f . bitsize . maximum . map magnitude
>   where magnitude ((x,y,z),_) = max (abs x) $ max (abs y) (abs z)
>         f m = ((-2^m, -2^m, -2^m), m + 1)

> explode :: Cube -> [Cube]
> explode ((x,y,z),m) = map (, m')
>     [ (x       , y       , z       )
>     , (x       , y       , z + 2^m')
>     , (x       , y + 2^m', z       )
>     , (x       , y + 2^m', z + 2^m')
>     , (x + 2^m', y       , z       )
>     , (x + 2^m', y       , z + 2^m')
>     , (x + 2^m', y + 2^m', z       )
>     , (x + 2^m', y + 2^m', z + 2^m')
>     ]
>   where m' = m - 1

> bitsize n = bitsize' 1 n
>   where bitsize' i n
>           | n < 2     = i
>           | otherwise = bitsize' (i + 1) (n `div` 2)

> touching :: Cube -> [Nanobot] -> [Nanobot]
> touching c = filter (\(p, r) -> inrange r p (nearest c p))

> nearest :: Cube -> Coord -> Coord
> nearest ((x, y, z), s) (a, b, c)
>   = (max x $ min a x', max y $ min b y', max z $ min c z')
>   where (x', y', z') = (x + 2^s - 1, y + 2^s - 1, z + 2^s - 1)

> inrange :: Radius -> Coord -> Coord -> Bool
> inrange r (a,b,c) (x,y,z) = abs (a - x) + abs (b - y) + abs (c - z) <= r

> parse :: String -> [Nanobot]
> parse = fmap parseline . lines

> parseline :: String -> Nanobot
> parseline str = ((x,y,z), r)
>   where [pos, rs] = words str
>         (x:y:z:_) = map read . splitOn ',' $ filter (`notElem` "pos=<>") pos
>         r = read $ drop 2 rs

> splitOn :: Eq a => a -> [a] -> [[a]]
> splitOn _ [] = []
> splitOn x xs = case post of
>     [y] -> if y == x then [pre,[]] else [pre]
>     _   -> pre : splitOn x (drop 1 post)
>   where (pre, post) = break (== x) xs

Basic Priority Queue Implementation

> data PQ k p = PQ (Map p (Set k)) (Map k p) deriving (Eq, Ord, Read, Show)

> empty :: PQ k p
> empty = PQ Map.empty Map.empty

> insert :: (Ord k, Ord p) => k -> p -> PQ k p -> PQ k p
> insert k p pq@(PQ ptok ktop) = case ktop Map.!? k of
>     Just p' -> if p < p'
>                then PQ ( Map.insertWith Set.union p (Set.singleton k)
>                        $ Map.update (remove k) p' ptok )
>                        ( Map.adjust (const p) k ktop )
>                else pq
>     _       -> PQ ( Map.insertWith Set.union p (Set.singleton k) ptok )
>                   ( Map.insert k p ktop )
>   where remove x xs
>           | Set.null xs' = Nothing
>           | otherwise    = Just xs'
>           where xs' = Set.delete x xs

> minViewWithPriority :: (Ord k, Ord p) => PQ k p -> Maybe ((k, p), PQ k p)
> minViewWithPriority (PQ ptok ktop) = case Map.minViewWithKey ptok of
>     Just v -> f v
>     _      -> Nothing
>   where f ((p, ks), m) = case Set.minView ks of
>           Just (k, rest) ->
>             Just ((k, p), PQ (g p rest m) (Map.delete k ktop))
>           _ -> Nothing
>         g a xs m
>           | Set.null xs = m
>           | otherwise   = Map.insert a xs m
