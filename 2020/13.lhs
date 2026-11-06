> import Data.Char (isDigit)

> main = do
>     (time, table) <- parse <$> getContents
>     putStr . show $ partA time (map snd table)
>     putStr "\t"
>     print . partB $ map negamod table

> partA :: Integer -> [Integer] -> Integer
> partA time ids
>    = uncurry (*) . minimum . flip zip ids
>    $ zipWith (-) ids (map (time `mod`) ids)

> partB :: [(Integer, Integer)] -> Integer
> partB [] = error "where is your input silly"
> partB (x:xs) = pump (fst x) (snd x) xs

> pump :: Integer -> Integer -> [(Integer, Integer)] -> Integer
> pump t x [] = t
> pump t x ((y, m):xs)
>   | t `mod` m == y = pump t (lcm x m) xs
>   | otherwise = pump (t + x) x ((y, m): xs)

> negamod :: (Integer, Integer) -> (Integer, Integer)
> negamod (0, y) = (0, y)
> negamod (x, y) = (y - (x `mod` y), y)

> parse :: String -> (Integer, [(Integer, Integer)])
> parse s = case lines s of
>             [x,y] -> (read x, map (fmap read) . filter isNum $ cwords y)
>     where isNum  = all isDigit . snd
>           cwords = zip [0..] . split ','

> split :: Eq a => a -> [a] -> [[a]]
> split _ [] = []
> split x xs = before : split x after
>     where (before, after) = drop 1 <$> break (== x) xs
