> import Data.Either (isLeft)
> import Data.Map (Map, (!), (!?), findMin, minViewWithKey)
> import Data.Set (Set)
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> type Coord     = (Int,Int) -- (row,col) for ordering sake
> type Track     = Map Coord (Set Coord)
> data Direction = E | N | S | W deriving (Eq, Ord, Read, Show)
> type Cart      = (Direction, Int)
> type Carts     = Map Coord Cart

> main = do
>     (track, carts) <- parse <$> getContents
>     let (row, col) = findCrash track carts
>     putStr (show col ++ "," ++ show row)
>     putStr "\t"
>     let (row', col') = partB track carts
>     putStrLn (show col' ++ "," ++ show row')

> advance :: Direction -> Coord -> Coord
> advance N (row, col) = (row - 1, col    )
> advance S (row, col) = (row + 1, col    )
> advance E (row, col) = (row    , col + 1)
> advance W (row, col) = (row    , col - 1)

> ccw, cw :: Direction -> Direction
> ccw E = N
> ccw N = W
> ccw W = S
> ccw S = E
> cw  E = S
> cw  S = W
> cw  W = N
> cw  N = E

> findCrash :: Track -> Carts -> Coord
> findCrash track
>     = either id (error "unreachable right")
>     . until isLeft (join . fmap (step track Map.empty)) . Right

> step :: Track -> Carts -> Carts -> Either Coord Carts
> step t moved open
>     = case minViewWithKey open of
>           Just (cart, open')
>               -> let (p', dn) = travel t cart in f p' dn open'
>           _   -> Right moved
>     where f pos cart unmoved
>               | pos `Map.member` moved = Left pos
>               | pos `Map.member` open  = Left pos
>               | otherwise = step t (Map.insert pos cart moved) unmoved

> partB :: Track -> Carts -> Coord
> partB t cs = fst . findMin $ until ((== 1) . Map.size) (stepB t Map.empty) cs

> stepB :: Track -> Carts -> Carts -> Carts
> stepB t moved open
>     = case minViewWithKey open of
>           Just (cart, open')
>               -> let (p', dn) = travel t cart in f p' dn open'
>           _   -> moved
>     where f pos cart unmoved
>               | pos `Map.member` moved = stepB t (clear moved) unmoved
>               | pos `Map.member` open  = stepB t moved (clear unmoved)
>               | otherwise = stepB t (Map.insert pos cart moved) unmoved
>               where clear = Map.delete pos

> travel :: Track -> (Coord, Cart) -> (Coord, Cart)
> travel track (p, (d, n))
>     = case Set.size (track ! p) of
>           2 -> head $ filter ((`Set.member` (track ! p)) . fst)
>                [ (advance      d  p, (    d, n))
>                , (advance (cw  d) p, (cw  d, n))
>                , (advance (ccw d) p, (ccw d, n)) ]
>           _ -> let d' = turn n d
>                in (advance d' p, (d', (n + 1) `mod` 3))
>     where turn 0 = ccw
>           turn 1 = id
>           turn 2 = cw
>           turn _ = error "how are you not 0-2"

> parse :: String -> (Track, Carts)
> parse xs = (readTrack xs, f <$> Map.fromList (findCarts xs))
>     where f '>' = (E, 0)
>           f '^' = (N, 0)
>           f '<' = (W, 0)
>           f 'v' = (S, 0)
>           f _   = error "bad cart"

> findCarts :: String -> [(Coord, Char)]
> findCarts = concat . zipWith findCartsL [0..] . lines
> findCartsL :: Int -> String -> [(Coord, Char)]
> findCartsL row = fmap f . filter ((`elem` "<v^>") . snd) . zip [0..]
>     where f (col, c) = ((row, col), c)

> readTrack :: String -> Track
> readTrack = Map.fromListWith Set.union . map (fmap Set.singleton) . readLines
> readLines :: String -> [(Coord,Coord)]
> readLines = concat . zipWith (\r -> readLine r 0) [0..] . lines
> readLine :: Int -> Int -> String -> [(Coord,Coord)]
> readLine row col (x:y:xs)
>     | x `elem` "<->" = left : right : rest
>     | x `elem` "^|v" = up   : down  : rest
>     | [x,y] == "/-"  = down : right : rest
>     | [x,y] == "/+"  = down : right : rest
>     | [x,y] == "/>"  = down : right : rest
>     | [x,y] == "/<"  = down : right : rest
>     | x == '/'       = up   : left  : rest
>     | [x,y] == "\\-" = up   : right : rest
>     | [x,y] == "\\+" = up   : right : rest
>     | [x,y] == "\\<" = up   : right : rest
>     | [x,y] == "\\>" = up   : right : rest
>     | x == '\\'      = down : left  : rest
>     | x == '+'       = left : right : down : up : rest
>     | otherwise      = rest
>     where rest  = readLine row (col + 1) (y:xs)
>           p     =     (row    , col    )
>           left  = (p, (row    , col - 1))
>           right = (p, (row    , col + 1))
>           up    = (p, (row - 1, col    ))
>           down  = (p, (row + 1, col    ))
> readLine row col [x]
>     | x `elem` "^|v" = [up  , down]
>     | x == '/'       = [up  , left]
>     | x == '\\'      = [down, left]
>     | otherwise      = []
>     where p     =     (row    , col    )
>           left  = (p, (row    , col - 1))
>           up    = (p, (row - 1, col    ))
>           down  = (p, (row + 1, col    ))
> readLine _ _ _ = []

> join :: Monad m => m (m a) -> m a
> join = (=<<) id
> apply :: Int -> (a -> a) -> a -> a
> apply n f x
>   | n == 0    = x
>   | n == 1    = f x
>   | even n    = apply d (f . f) $   x
>   | otherwise = apply d (f . f) $ f x
>   where d = n `div` 2
