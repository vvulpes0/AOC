> import Data.Map (Map)
> import Data.Set (Set)
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> type Coord = (Int, Int, Int, Int)

> main = do
>   m <- (foldr add Map.empty . parse) <$> getContents
>   print . Map.size . transpose $ parent m <$> m

> parse :: String -> [Coord]
> parse = map (read . ('(':) . (++")")) . lines

> manhattan :: Coord -> Coord -> Int
> manhattan (a1, a2, a3, a4) (b1, b2, b3, b4)
>   = abs (a1 - b1) + abs (a2 - b2) + abs (a3 - b3) + abs (a4 - b4)

> parent :: Map Coord Coord -> Coord -> Coord
> parent m c = let c' = m Map.! c in if c == c' then c else parent m c'

> add :: Coord -> Map Coord Coord -> Map Coord Coord
> add c m = Map.fromList (map (,c) (c:ps)) `Map.union` m
>   where ks = Map.filterKeys (\k -> manhattan k c <= 3) m
>         ps = Map.elems $ parent m <$> ks

> transpose :: (Ord k, Ord a) => Map k a -> Map a (Set k)
> transpose = Map.fromList . map flob . Map.assocs
>   where flob (a,b) = (b, Set.singleton a)
