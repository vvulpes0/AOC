> import Data.Bifunctor (first)
> import Data.Map (Map, (!))
> import Data.Set (Set)
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> type Coord = (Int, Int)
> data Cell = Open | Tree | Lumberyard deriving (Eq, Ord, Read, Show)

> main = do
>   area <- parse <$> getContents
>   putStr . show $ partA area
>   putStr "\t"
>   print $ partB area

> display :: Map Coord Cell -> IO ()
> display = display' . Map.assocs
>   where display' [] = return ()
>         display' (((r,c),x):xs) = display'' (((r,c),x):rowrest) >> display' rest
>           where (rowrest, rest) = span ((== r) . fst . fst) xs
>         display'' = putStrLn . map (uncell . snd)
>         uncell Open = '.'
>         uncell Tree = '|'
>         uncell _    = '#'

> partA :: Map Coord Cell -> Integer
> partA area = resourcevalue . fst
>            $ apply 10 (uncurry step) (area, Map.keysSet area)

> partB :: Map Coord Cell -> Integer
> partB area = resourcevalue . fst
>            $ apply (start + offset) (uncurry step) base
>   where base = (area, Map.keysSet area)
>         seed = (0, Map.empty, base)
>         hash y = Map.filter (/= Open) y
>         go (n, m, y) = ( n + 1
>                        , Map.insert (hash $ fst y) n m
>                        , uncurry step y )
>         good (n, m, y) = hash (fst y) `Map.member` m
>         extract (n, m, y) = (m ! hash (fst y), n)
>         (start, end) = extract $ until good go seed
>         offset       = (1000000000 - start) `mod` (end - start)

> resourcevalue :: Map Coord Cell -> Integer
> resourcevalue area = f Tree * f Lumberyard
>   where f k = toInteger . Map.size $ Map.filter (== k) area

> step :: Map Coord Cell -> Set Coord -> (Map Coord Cell, Set Coord)
> step area changed
>   = ( Map.fromSet (const Tree) newt `Map.union`
>       Map.fromSet (const Lumberyard) newl `Map.union`
>       Map.fromSet (const Open) newo `Map.union`
>       area
>     , Set.unions [newt, newl, newo] )
>   where keeprange   = Set.intersection (Map.keysSet area)
>         inspect     = keeprange . Set.unions
>                     $ neighbourhood <$> Set.toList changed
>         (waso,is)   = Set.partition ((== Open) . (area !)) inspect
>         (wast,wasl) = Set.partition ((== Tree) . (area !)) is
>         newt        = Set.filter ((>= 3) . count Tree) waso
>         newl        = Set.filter ((>= 3) . count Lumberyard) wast
>         newo        = Set.filter (\p -> count Lumberyard p == 1
>                                      || count Tree p == 0) wasl
>         count x p   = Set.size . Set.filter ((== x) . (area !))
>                     . keeprange $ neighbourhood p

> parse :: String -> Map Coord Cell
> parse = fmap mkcell . Map.fromDistinctAscList . enumerate2 . lines
>   where mkcell '|' = Tree
>         mkcell '#' = Lumberyard
>         mkcell  _  = Open

> enumerate :: [a] -> [(Int, a)]
> enumerate = zip [0..]
> enumerate2 :: [[a]] -> [(Coord, a)]
> enumerate2 = concatMap (uncurry splat) . enumerate . fmap enumerate
>   where splat r = map (first (r,))

> neighbourhood :: Coord -> Set Coord
> neighbourhood (r, c) = Set.fromDistinctAscList
>  [ (r - 1, c - 1), (r - 1, c    ), (r - 1, c + 1)
>  , (r    , c - 1), (r    , c    ), (r    , c + 1)
>  , (r + 1, c - 1), (r + 1, c    ), (r + 1, c + 1) ]

> apply :: Int -> (a -> a) -> a -> a
> apply n f
>   | n == 0    = id
>   | n == 1    = f
>   | even n    = apply d (f . f)
>   | otherwise = apply d (f . f) . f
>   where d = n `div` 2
