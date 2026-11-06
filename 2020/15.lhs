> import Data.Map (Map, insert)
> import qualified Data.Map as Map

> type State = (Integer, Map Integer Integer, Integer)

> main = do
>   start <- (initialState . read . ('[' :) . (++ "]")) <$> getContents
>   putStr . show $ get 2020 start
>   putStr "\t"
>   print $ get 30000000 start

> get :: Integer -> State -> Integer
> get n state = (\(_,_,p) -> p) $ until (\(t,_,_) -> t == n) step state

> initialState :: [Integer] -> State
> initialState input = f $ zip input [1..]
>     where f xs = let (p,t) = last xs in (t, Map.fromList $ init xs, p)

> step :: State -> State
> step (t, before, previous)
>   = case before Map.!? previous of
>       Just p  -> (t + 1, insert previous t before, t - p)
>       Nothing -> (t + 1, insert previous t before, 0    )
