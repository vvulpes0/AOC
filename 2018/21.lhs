> import Data.Bits ((.|.))
> import Data.Set (Set)
> import qualified Data.Set as Set

> main = do
>   program <- lines <$> getContents
>   let ("seti":basestr:_)  = concat . map words $ drop  8 program
>   let ("muli":_:mulstr:_) = concat . map words $ drop 12 program
>   let base = read basestr
>   let mul = read mulstr
>   putStr . show $ next base mul 0
>   putStr "\t"
>   print $ partB base mul

> partB :: Int -> Int -> Int
> partB base mul = go Set.empty $ iterate (next base mul) 0
>   where go s (x:y:xs)
>           | y `Set.member` s = x
>           | otherwise = go (Set.insert x s) (y:xs)

> next :: Int -> Int -> Int -> Int
> next base mul n = next' (n .|. 65536) base
>   where next' 0 r3 = r3
>         next' n r3 = next' d r3'
>           where r3'   = (((r3 + m) `mod` 16777216) * mul) `mod` 16777216
>                 (d,m) = n `divMod` 256
