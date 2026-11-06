> import Data.Set (Set)
> import qualified Data.Set as Set

     East is (+1,  0)
     West is (-1,  0)
Northeast is ( 0, +1)
Southwest is ( 0, -1)
Northwest is (-1, +1) (northeast of west)
Southeast is (+1, -1) (southwest of east)

> type Coord = (Int, Int)

> main = do
>   input <- parse <$> getContents
>   putStr . show $ partA input
>   putStr "\t"
>   print $ partB input

> parse :: String -> Set Coord
> parse = foldr fliptile Set.empty . lines

> partA :: Set Coord -> Int
> partA = Set.size

> partB :: Set Coord -> Int
> partB s = Set.size . snd $ apply 100 day (s, s)

> move :: Coord -> String -> Coord
> move (x, y) ('s':'e':xs) = move (x + 1, y - 1) xs
> move (x, y) ('s':'w':xs) = move (x    , y - 1) xs
> move (x, y) ('n':'e':xs) = move (x    , y + 1) xs
> move (x, y) ('n':'w':xs) = move (x - 1, y + 1) xs
> move (x, y) ('e':    xs) = move (x + 1, y    ) xs
> move (x, y) ('w':    xs) = move (x - 1, y    ) xs
> move (x, y) _            =      (x    , y)

> fliptile :: String -> Set Coord -> Set Coord
> fliptile s cs
>   | c `Set.member` cs = Set.delete c cs
>   | otherwise         = Set.insert c cs
>   where c = move (0, 0) s

> day :: (Set Coord, Set Coord) -> (Set Coord, Set Coord)
> day (changed, active) = ( turnoff `Set.union` turnon
>                         , Set.unions [stayon, turnon, untouched] )
>     where ns'               = Set.unions $ Set.map neighbours changed
>           ns                = ns' `Set.union` changed
>           count n           = Set.size . Set.intersection active
>                             $ neighbours n
>           (on, untouched)   = Set.partition (`Set.member` ns) active
>           off               = ns `Set.difference` active
>           good x            = x == 1 || x == 2
>           (stayon, turnoff) = Set.partition (good . count) on
>           turnon            = Set.filter ((== 2) . count) off

> neighbours :: Coord -> Set Coord
> neighbours (x, y) = Set.fromDistinctAscList
>     [ (x - 1, y    ), (x - 1, y + 1)
>     , (x    , y - 1), (x    , y + 1)
>     , (x + 1, y - 1), (x + 1, y    ) ]

> apply :: Int -> (a -> a) -> a -> a
> apply n f x
>   | n == 0    = x
>   | n == 1    = f x
>   | even n    = apply d (f . f) $   x
>   | otherwise = apply d (f . f) $ f x
>   where d = n `div` 2
