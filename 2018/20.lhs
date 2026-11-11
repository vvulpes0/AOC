> import Data.Map (Map)
> import Data.Set (Set)
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> type Coord = (Int, Int)
> data Direction = E | N | W | S deriving (Eq, Ord, Read, Show)

> main = do
>   (a,b) <- solve <$> getContents
>   putStrLn $ show a ++ "\t" ++ show b

> solve :: String -> (Int, Int)
> solve input = (maximum ds, length $ filter (>= 1000) ds)
>   where ds = Map.elems . dists $ match input

> dists :: Map Coord (Set Direction) -> Map Coord Int
> dists m = dists' 0 m Set.empty (Set.singleton (0,0)) Map.empty
> dists' :: Int -> Map Coord (Set Direction) -> Set Coord -> Set Coord
>        -> Map Coord Int -> Map Coord Int
> dists' d layout closed open mi
>   | Set.null open = mi
>   | otherwise = dists' (d + 1) layout closed' open' mi'
>   where closed' = closed `Set.union` open
>         open'   = flip Set.difference closed'
>                 . Set.unions . Map.elems
>                 . flip Map.restrictKeys open
>                 $ Map.mapWithKey go layout
>         mi'     = Map.fromSet (const d) open `Map.union` mi
>         go p    = Set.map (flip advance p)

> match :: String -> Map Coord (Set Direction)
> match xs = m
>   where (m, _, "") = match' Set.empty Map.empty (Set.singleton (0,0)) xs
> match' :: Set Coord -> Map Coord (Set Direction) -> Set Coord -> String
>        -> (Map Coord (Set Direction), Set Coord, String)
> match' base m at ('^':xs) = match' base m at xs
> match' base m at ('(':xs) = match' base m' ats rest
>   where (m', ats, rest) = match' at m at xs
> match' base m at ('|':xs) = (m', at `Set.union` ats, rest)
>   where (m', ats, rest) = match' base m base xs
> match' _    m at (')':xs) = (m, at, xs)
> match' _    m at ('$':xs) = (m, at, [])
> match' base m at (d':xs)  = match' base m' (Set.map (advance d) at) xs
>   where d    = dir d'
>         outs = foldr (uncurry (Map.insertWith Set.union)) m
>              . map (,Set.singleton d) $ Set.toList at
>         m'   = foldr (uncurry (Map.insertWith Set.union)) outs
>              . map (\p -> (advance d p,Set.singleton (opposite d)))
>              $ Set.toList at
> match' _    m at _        = (m, at, [])

> dir :: Char -> Direction
> dir 'E' = E
> dir 'N' = N
> dir 'W' = W
> dir 'S' = S
> dir _   = error "not a direction"

> advance :: Direction -> Coord -> Coord
> advance E (x, y) = (x + 1, y    )
> advance N (x, y) = (x    , y + 1)
> advance W (x, y) = (x - 1, y    )
> advance S (x, y) = (x    , y - 1)

> opposite :: Direction -> Direction
> opposite E = W
> opposite N = S
> opposite W = E
> opposite S = N
