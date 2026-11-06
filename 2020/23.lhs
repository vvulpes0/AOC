> import Data.Char (isDigit)
> import Data.IntMap.Strict (IntMap, (!), (!?), insert)
> import qualified Data.IntMap.Strict as IntMap

> type State = (Int, IntMap Int)

> tinput :: [Int]
> tinput = map (read . (:[])) "389125467"

> main = do
>     input <- (map (read . pure) . filter isDigit) <$> getContents
>     let megainput = input ++ [(maximum input + 1)..1000000]
>     putStr . show $ partA input
>     putStr "\t"
>     print $ partB megainput

> step :: State -> State
> step (current, list) = list' `seq` (list' ! current, list')
>     where x = list ! current
>           y = list ! x
>           z = list ! y
>           smaller 0 = smaller (fst (IntMap.findMax list))
>           smaller n | n `elem` [x,y,z] = smaller (n - 1)
>                     | otherwise        = n
>           destination = smaller (current - 1)
>           list' = insert current (list ! z)
>                 . insert destination x
>                 $ insert z (list ! destination) list

> makeList :: [Int] -> IntMap Int
> makeList (x:xs) = IntMap.fromList $ zip (x:xs) (xs ++ [x])
> makeList _      = IntMap.empty

> parse :: String -> [Int]
> parse = map (read . pure) . filter isDigit

> partA :: [Int] -> Integer
> partA = read . drop 1 . wrap 1 . snd . apply 100 step . go
>     where go xs@(x:_) = (x, makeList xs)
>           wrap n m | m ! n == 1 = show n
>                    | otherwise  = show n ++ wrap (m ! n) m

> partB :: [Int] -> Integer
> partB = out . snd . apply 10000000 step . go
>     where go xs@(x:_) = (x, makeList xs)
>           out m = let a = (m ! 1) in toInteger a * toInteger (m ! a)

> apply :: Int -> (a -> a) -> a -> a
> apply n f x
>   | n == 0    = x
>   | n == 1    = f x
>   | even n    = apply d (f . f) $   x
>   | otherwise = apply d (f . f) $ f x
>   where d = n `div` 2
