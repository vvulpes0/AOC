> import Data.Char (isDigit)
> import Data.List (nub, unfoldr, unsnoc)
> import Data.Set (Set)
> import qualified Data.Set as Set

> type Coord = (Int, Int)
> data Water = Running Coord | Resting Coord deriving (Eq, Ord, Read, Show)

> main = do
>   clay <- parse <$> getContents
>   let (a, b) = solve clay
>   putStrLn $ show a ++ "\t" ++ show b

> solve :: Set Coord -> (Int, Int)
> solve clay = ( Set.size (Set.filter ((>= miny) . snd) waters)
>              , Set.size (Set.filter ((>= miny) . snd) resting) )
>   where ys   = Set.map snd clay
>         miny = Set.findMin ys
>         maxy = Set.findMax ys
>         waters = Set.union resting running
>         (resting, running)
>              = run maxy clay [Running (500, miny - 1)]
>                (Set.empty, Set.empty)

> run :: Int -> Set Coord -> [Water]
>     -> (Set Coord, Set Coord) -> (Set Coord, Set Coord)
> run maxy clay (Running p : ws) w = fall maxy clay p ws w
> run maxy clay (Resting p : ws) w = fill maxy clay p ws w
> run _ _ _ w = w

> fall :: Int -> Set Coord -> Coord -> [Water]
>      -> (Set Coord, Set Coord) -> (Set Coord, Set Coord)
> fall maxy clay q queue water@(resting, running)
>   = case unsnoc down of
>       Just (_, p) -> run maxy clay (queue ++ added p) (resting, running')
>       _ -> run maxy clay queue water
>   where down = unfoldr next q
>         stop = clay `Set.union` resting
>         next c@(x, y)
>           | y > maxy           = Nothing
>           | c `Set.member` stop = Nothing
>           | otherwise           = Just (c, n)
>           where n = (x, y + 1)
>         running' = running `Set.union` Set.fromList down
>         added (x', y')
>           | (x', y' + 1) `Set.member` stop = [Resting (x', y')]
>           | otherwise = []

> fill :: Int -> Set Coord -> Coord -> [Water]
>      -> (Set Coord, Set Coord) -> (Set Coord, Set Coord)
> fill maxy clay q@(qx,qy) queue water@(resting, running)
>   = run maxy clay (nub $ queue ++ added) (resting', running')
>   where lefts     = unfoldr nextl q
>         rights    = unfoldr nextr q
>         ground    = clay `Set.union` resting
>         blefter   = left . maybe q snd $ unsnoc lefts
>         brighter  = right . maybe q snd $ unsnoc rights
>         clayleft  = blefter `Set.member` clay
>         clayright = brighter `Set.member` clay
>         bounded   = clayleft && clayright
>         resting'
>           | bounded   = Set.unions [resting, Set.fromList (lefts ++ rights)]
>           | otherwise = resting
>         running'
>           | bounded   = running
>           | otherwise = Set.unions [running, Set.fromList (lefts ++ rights)]
>         left (x, y) = (x - 1, y)
>         nextl c@(x, y)
>           | below `Set.notMember` ground = Nothing
>           | c `Set.member` clay = Nothing
>           | otherwise = Just (c, left c)
>           where below = (x, y + 1)
>         right (x, y) = (x + 1, y)
>         nextr c@(x, y)
>           | below `Set.notMember` ground = Nothing
>           | c `Set.member` clay = Nothing
>           | otherwise = Just (c, right c)
>           where below = (x, y + 1)
>         added
>           | bounded   = [Resting (qx, qy - 1)]
>           | clayleft  = [Running brighter]
>           | clayright = [Running blefter]
>           | otherwise = [Running blefter, Running brighter]

> parse :: String -> Set Coord
> parse = Set.unions . fmap parseline . lines
> parseline :: String -> Set Coord
> parseline ('x':'=':xs) = Set.fromDistinctAscList $ (x,) <$> [y1..y2]
>   where (xcs, ycss)  = break (== ',') xs
>         (yc1s, yc2s) = break (== '.') ycss
>         r = read . filter isDigit
>         x = r xcs
>         y1 = r yc1s
>         y2 = r yc2s
> parseline ('y':'=':ys) = Set.fromDistinctAscList $ (,y) <$> [x1..x2]
>   where (ycs, xcss)  = break (== ',') ys
>         (xc1s, xc2s) = break (== '.') xcss
>         r = read . filter isDigit
>         y = r ycs
>         x1 = r xc1s
>         x2 = r xc2s
> parseline _ = Set.empty
