> import Data.List (sort)

> main = do
>     input <- (map read . lines) <$> getContents
>     let chain  = 0 : sort input ++ [maximum input + 3]
>     let deltas = zipWith (-) (drop 1 chain) chain
>     putStr . show $ partA deltas
>     putStr "\t"
>     print $ partB deltas

> partA :: [Integer] -> Int
> partA xs = length (filter (== 1) xs) * length (filter (== 3) xs)

> partB :: [Integer] -> Integer
> partB xs = product . map f $ onespans xs
>     where f n = ways . take (n + 1) $ iterate succ 0

> onespans :: [Integer] -> [Int]
> onespans [] = []
> onespans xs = length a : onespans ys
>     where (a, (_, ys)) = break (== 1) <$> span (== 1) xs

> ways :: [Integer] -> Integer
> ways (x:y:z:xs)
>   | z - x < 4 = ways (x:z:xs) + rest
>   | otherwise = rest
>   where rest = ways (y:z:xs)
> ways _ = 1
