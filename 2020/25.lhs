> main = do
>   (ckey, dkey) <- parse <$> getContents
>   let cls = loopsize ckey
>   print $ transform cls dkey 1

> parse :: String -> (Integer, Integer)
> parse = (\(a:b:_) -> (a, b)) . map read . lines

> loopsize :: Integer -> Int
> loopsize key = length . takeWhile (/= key) $ iterate (transform1 7) 1

> transform1 :: Integer -> Integer -> Integer
> transform1 subject value = (subject*value) `mod` 20201227

> transform :: Int -> Integer -> Integer -> Integer
> transform n subject value
>   | n == 0    = value
>   | n == 1    = subject # value
>   | even n    = transform d (subject # subject) value
>   | otherwise = transform d (subject # subject) (subject # value)
>   where d = n `div` 2
>         x # y = (x*y) `mod` 20201227
