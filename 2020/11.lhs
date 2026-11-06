> import Data.Map (Map)
> import Data.Set (Set)
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> main = do
>     (inputA, inputB) <- parse <$> getContents
>     putStr . show . Set.size $ fixpoint (evolve inputA 4) Set.empty
>     putStr "\t"
>     print . Set.size $ fixpoint (evolve inputB 5) Set.empty

> type Pos = (Int, Int)
> type Graph = Map Pos (Set Pos)

> fixpoint :: Eq a => (a -> a) -> a -> a
> fixpoint f x = fst $ until (uncurry (==)) (\(_,a) -> (a, f a)) (x, f x)

> evolve :: Graph -> Int -> Set Pos -> Set Pos
> evolve g t xs = fill (== 0) empties `Set.union` fill (< t) xs
>     where count x = maybe 0 (Set.size . Set.intersection xs) (g Map.!? x)
>           empties = Map.keysSet g `Set.difference` xs
>           fill p  = Set.filter (p . count)

> parse :: String -> (Graph, Graph)
> parse xs = (handle addCellA xs, handle addCellB xs)
>    where handle f = foldr (addLine f) Map.empty . zip [0..] . lines

> addLine :: (Int -> (Int, Char) -> Graph -> Graph)
>         -> (Int, String) -> Graph -> Graph
> addLine f (r, s) g = foldr (f r) g $ zip [0..] s

> addCellA :: Int -> (Int, Char) -> Graph -> Graph
> addCellA r (c, 'L') g
>     = Map.insert (r,c) (Map.keysSet g') (Set.insert (r,c) <$> g')
>       `Map.union` g
>     where ns = Set.fromList [(r, c+1), (r+1, c-1), (r+1, c), (r+1, c+1)]
>           g' = Map.restrictKeys g ns
> addCellA _ _ g = g

> addCellB :: Int -> (Int, Char) -> Graph -> Graph
> addCellB r (c, 'L') g
>     = Map.insert (r,c) (Map.keysSet g') (Set.insert (r,c) <$> g')
>       `Map.union` g
>     where go p = maybe Set.empty Set.singleton . Set.lookupMin
>                . Set.filter p $ Map.keysSet g
>           cn = go (\(y,_) -> y == r)
>           rn = go (\(_,x) -> x == c)
>           dr = go (\(y,x) -> (y - r) == (x - c))
>           dl = go (\(y,x) -> (y - r) == (c - x))
>           g' = Map.restrictKeys g (Set.unions [cn,rn,dr,dl])
> addCellB _ _ g = g
