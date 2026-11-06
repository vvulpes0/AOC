> import Data.Map (Map)
> import Data.Set (Set)
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> type Position = (Integer, Integer, Integer, Integer)
> type State = (Set Position, Set Position)

> main = do
>   input <- parse <$> getContents
>   putStr . show $ go neighboursA input
>   putStr "\t"
>   print $ go neighboursB input

> go :: (Position -> Set Position) -> Set Position -> Int
> go nf ps = Set.size . snd $ apply 6 (step nf) (ps, ps)

> apply :: Int -> (a -> a) -> a -> a
> apply 0 _ a = a
> apply 1 f a = f a
> apply n f a
>   | even n = apply (n `div` 2) (f . f)    a
>   | odd  n = apply (n `div` 2) (f . f) (f a)

> step :: (Position -> Set Position) -> State -> State
> step neighbours (changed, active)
>     = ( Set.difference on stayon `Set.union` comeon
>       , Set.unions [untouched, stayon, comeon]
>       )
>     where toconsider = Set.union changed
>                      . Set.unions . map neighbours $ Set.toList changed
>           untouched  = active `Set.difference` toconsider
>           (on, off)  = Set.partition (`Set.member` active) toconsider
>           stayon     = Set.filter ((`elem` [2,3]) . count) on
>           comeon     = Set.filter ((== 3) . count) off
>           count n    = Set.size (neighbours n `Set.intersection` active)

> parse :: String -> Set Position
> parse = Set.fromList
>       . concat . zipWith (\y xs -> (,y,0,0) <$> xs) [0..]
>       . map (map fst . filter ((== '#') . snd) . zip [0..])
>       . lines

> neighboursA :: Position -> Set Position
> neighboursA (x,y,z,t) = Set.fromDistinctAscList
>   [ (x-1, y-1, z-1, t), (x-1, y-1, z  , t), (x-1, y-1, z+1, t)
>   , (x-1, y  , z-1, t), (x-1, y  , z  , t), (x-1, y  , z+1, t)
>   , (x-1, y+1, z-1, t), (x-1, y+1, z  , t), (x-1, y+1, z+1, t)
>   , (x  , y-1, z-1, t), (x  , y-1, z  , t), (x  , y-1, z+1, t)
>   , (x  , y  , z-1, t), {-              -}  (x  , y  , z+1, t)
>   , (x  , y+1, z-1, t), (x  , y+1, z  , t), (x  , y+1, z+1, t)
>   , (x+1, y-1, z-1, t), (x+1, y-1, z  , t), (x+1, y-1, z+1, t)
>   , (x+1, y  , z-1, t), (x+1, y  , z  , t), (x+1, y  , z+1, t)
>   , (x+1, y+1, z-1, t), (x+1, y+1, z  , t), (x+1, y+1, z+1, t)
>   ]

> neighboursB :: Position -> Set Position
> neighboursB (x,y,z,t) = Set.fromDistinctAscList
>   [ (x-1, y-1, z-1, t-1), (x-1, y-1, z-1, t  ), (x-1, y-1, z-1, t+1)
>   , (x-1, y-1, z  , t-1), (x-1, y-1, z  , t  ), (x-1, y-1, z  , t+1)
>   , (x-1, y-1, z+1, t-1), (x-1, y-1, z+1, t  ), (x-1, y-1, z+1, t+1)
>   , (x-1, y  , z-1, t-1), (x-1, y  , z-1, t  ), (x-1, y  , z-1, t+1)
>   , (x-1, y  , z  , t-1), (x-1, y  , z  , t  ), (x-1, y  , z  , t+1)
>   , (x-1, y  , z+1, t-1), (x-1, y  , z+1, t  ), (x-1, y  , z+1, t+1)
>   , (x-1, y+1, z-1, t-1), (x-1, y+1, z-1, t  ), (x-1, y+1, z-1, t+1)
>   , (x-1, y+1, z  , t-1), (x-1, y+1, z  , t  ), (x-1, y+1, z  , t+1)
>   , (x-1, y+1, z+1, t-1), (x-1, y+1, z+1, t  ), (x-1, y+1, z+1, t+1)
>   , (x  , y-1, z-1, t-1), (x  , y-1, z-1, t  ), (x  , y-1, z-1, t+1)
>   , (x  , y-1, z  , t-1), (x  , y-1, z  , t  ), (x  , y-1, z  , t+1)
>   , (x  , y-1, z+1, t-1), (x  , y-1, z+1, t  ), (x  , y-1, z+1, t+1)
>   , (x  , y  , z-1, t-1), (x  , y  , z-1, t  ), (x  , y  , z-1, t+1)
>   , (x  , y  , z  , t-1), {-                -}  (x  , y  , z  , t+1)
>   , (x  , y  , z+1, t-1), (x  , y  , z+1, t  ), (x  , y  , z+1, t+1)
>   , (x  , y+1, z-1, t-1), (x  , y+1, z-1, t  ), (x  , y+1, z-1, t+1)
>   , (x  , y+1, z  , t-1), (x  , y+1, z  , t  ), (x  , y+1, z  , t+1)
>   , (x  , y+1, z+1, t-1), (x  , y+1, z+1, t  ), (x  , y+1, z+1, t+1)
>   , (x+1, y-1, z-1, t-1), (x+1, y-1, z-1, t  ), (x+1, y-1, z-1, t+1)
>   , (x+1, y-1, z  , t-1), (x+1, y-1, z  , t  ), (x+1, y-1, z  , t+1)
>   , (x+1, y-1, z+1, t-1), (x+1, y-1, z+1, t  ), (x+1, y-1, z+1, t+1)
>   , (x+1, y  , z-1, t-1), (x+1, y  , z-1, t  ), (x+1, y  , z-1, t+1)
>   , (x+1, y  , z  , t-1), (x+1, y  , z  , t  ), (x+1, y  , z  , t+1)
>   , (x+1, y  , z+1, t-1), (x+1, y  , z+1, t  ), (x+1, y  , z+1, t+1)
>   , (x+1, y+1, z-1, t-1), (x+1, y+1, z-1, t  ), (x+1, y+1, z-1, t+1)
>   , (x+1, y+1, z  , t-1), (x+1, y+1, z  , t  ), (x+1, y+1, z  , t+1)
>   , (x+1, y+1, z+1, t-1), (x+1, y+1, z+1, t  ), (x+1, y+1, z+1, t+1)
>   ]
