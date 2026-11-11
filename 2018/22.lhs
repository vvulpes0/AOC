> import Control.Monad (join)
> import Data.Bifunctor (first)
> import Data.Function (on)
> import Data.Map (Map)
> import Data.Set (Set)
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> type Coord = (Int, Int)
> data RegionType = Rocky | Narrow | Wet deriving (Eq, Ord, Read, Show)
> data Tool = Gear | Torch | Neither deriving (Eq, Ord, Read, Show)
> type State = (Coord, Tool)

> data PQ k p = PQ (Map p (Set k)) (Map k p) deriving (Eq, Ord, Read, Show)

> main = do
>   let depth = 4848
>   let target = (15,700)
>   putStr . show $ partA depth target
>   putStr "\t"
>   maybe (putStrLn "error") print $ partB depth target

> partA :: Int -> Coord -> Integer
> partA depth target = sum . Map.elems $ risk <$> cave depth target

> partB :: Int -> Coord -> Maybe Int
> partB depth target = search (regions depth target) target m q
>   where q = insert ((0,0), Torch) 0 empty
>         m = Map.singleton ((0,0), Torch) 0

> cave :: Int -> Coord -> Map Coord RegionType
> cave depth (tx, ty)
>   = fmap (regiontype . erosion depth)
>   . Map.fromList . enumerate2
>   . take (ty + 1) . map (take (tx + 1)) $ geologicIndices depth (tx, ty)

> risk :: RegionType -> Integer
> risk Rocky = 0
> risk Wet   = 1
> risk _     = 2

A* search with Manhattan-distance heuristic:
  initial state can be reached in 0 time
  expand from there via priority queue:
  extract the minimum-priority node and inspect its neighbours:
    for each neighbour:
      if it was reached more quickly than before (or for the first time):
        record new time and add it to the priority queue
        with an updated estimate of time-to-reach-target
        [this estimate _must not_ overestimate]
  when eventually the target is reached, its time is true

> search :: [[RegionType]] -> Coord -> Map State Int -> PQ State Int
>        -> Maybe Int
> search rs target dists pq@(PQ ptok ktop)
>   = join . fmap f $ minView pq
>   where f (q, rest)
>           | q == (target, Torch) = Just n
>           | otherwise = search rs target dists' rest'
>           where n = dists Map.! q
>                 new = transition rs q
>                 add (time, q) (d, r)
>                   | maybe True (n + time <) (dists Map.!? q)
>                     = ( Map.insertWith min q (n + time) d
>                       , insert q (n + time + h q) r )
>                   | otherwise = (d, r)
>                 (dists', rest') = foldr add (dists, rest) new
>                 h ((x,y),_) = abs (x - fst target) + abs (y - snd target)

> transition :: [[RegionType]] -> State -> Set (Int, State)
> transition rs ((x,y),t) = Set.fromList $ filter (valid . snd)
>   [ (1, ((x - 1, y    ), t      ))
>   , (1, ((x    , y - 1), t      ))
>   , (1, ((x    , y + 1), t      ))
>   , (1, ((x + 1, y    ), t      ))
>   , (7, ((x    , y    ), Gear   ))
>   , (7, ((x    , y    ), Torch  ))
>   , (7, ((x    , y    ), Neither)) ]
>   where valid ((x',y'),t')
>          | t' /= t   = x' == x && y' == y && validFor (rs!!y'!!x') t'
>          | otherwise = x' >= 0 && y' >= 0 && validFor (rs!!y'!!x') t'
>         validFor Rocky  Neither = False
>         validFor Rocky  _       = True
>         validFor Wet    Torch   = False
>         validFor Narrow Gear    = False
>         validFor _      _       = True

> regions :: Int -> Coord -> [[RegionType]]
> regions depth target
>   = map (map (regiontype . erosion depth)) $ geologicIndices depth target

> geologicIndices :: Int -> Coord -> [[Integer]]
> geologicIndices depth (tx, ty) = streamFrom 1 $ map (16807*) [0..]
>   where streamFrom n xs = xs : streamFrom (n + 1) ys
>           where ys = 48271*n : zipWith f ys (drop 1 $ zip [0..] xs)
>                 f y (c,x) = if n == toInteger ty && c == toInteger tx
>                             then 0
>                             else ((*) `on` erosion depth) x y

> regiontype :: Integer -> RegionType
> regiontype e = case e `mod` 3 of
>   0 -> Rocky
>   1 -> Wet
>   _ -> Narrow

> erosion :: Int -> Integer -> Integer
> erosion depth = flip mod 20183 . (+ toInteger depth)

> enumerate :: [a] -> [(Int, a)]
> enumerate = zip [0..]
> enumerate2 :: [[a]] -> [(Coord, a)]
> enumerate2 = concatMap (uncurry splat) . enumerate . fmap enumerate
>   where splat y = map (first (,y))

> display tx ty c = putStr . unlines . map (map (put . (c Map.!)))
>                 $ map (zip [0..tx] . repeat) [0..ty]
>   where put Rocky = '.'
>         put Wet = '='
>         put _ = '|'


Basic Priority Queue Implementation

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

> minView :: (Ord k, Ord p) => PQ k p -> Maybe (k, PQ k p)
> minView (PQ ptok ktop) = case Map.minViewWithKey ptok of
>     Just v -> f v
>     _      -> Nothing
>   where f ((p, ks), m) = case Set.minView ks of
>           Just (k, rest) ->
>             Just (k, PQ (g p rest m) (Map.delete k ktop))
>           _ -> Nothing
>         g a xs m
>           | Set.null xs = m
>           | otherwise   = Map.insert a xs m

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
