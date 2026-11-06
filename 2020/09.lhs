> import Data.List (inits)

> toConsider = 25

> main = do
>     input <- parse <$> getContents
>     let x = partA input
>     putStr (show x)
>     putStr "\t"
>     print $ partB input x

> partA :: [Integer] -> Integer
> partA xs = sum . take 1 . snd $ until stop (uncurry advance) start
>     where stop (sb, (x:xs)) = not (isvalid sb x)
>           stop _ = True
>           start = applyN toConsider (uncurry advance) ([], xs)

> partB :: [Integer] -> Integer -> Integer
> partB xs target = case seqs of
>                     (s:_) -> minimum s + maximum s
>                     _     -> partB (drop 1 xs) target
>   where seqs = map fst
>              . filter ((== target) . snd)
>              . takeWhile ((<= target) . snd)
>              . map (\s -> (s, sum s)) . drop 1 $ inits xs

> type SumBlock = (Integer, [Maybe Integer])

> advance :: [SumBlock] -> [Integer] -> ([SumBlock], [Integer])
> advance out (x:xs) = (take toConsider ((x,[]) : apply out), xs)
>     where apply ((y, vs):ys) = (y, take (toConsider - 1) (s:vs)) : apply ys
>             where s = if x == y then Nothing else Just (x + y)
>           apply [] = []

> isvalid :: [SumBlock] -> Integer -> Bool
> isvalid block n = Just n `elem` concatMap snd block

> applyN :: Int -> (a -> a) -> a -> a
> applyN 0 _ a = a
> applyN 1 f a = f a
> applyN n f a = applyN d (f . f) (if m == 0 then a else f a)
>     where (d,m) = n `divMod` 2

> parse :: String -> [Integer]
> parse = map read . lines
