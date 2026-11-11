> import Data.Char (isDigit)
> import Data.List (isPrefixOf)
> import Data.Maybe (fromJust)
> import Data.Sequence (Seq, (<|), (|>), (><), (!?))
> import qualified Data.Sequence as Seq

> main = do
>     numstr <- filter isDigit <$> getContents
>     putStr . show $ partA (read numstr)
>     putStr "\t"
>     print . find (map (read . pure) numstr) $ values board

> partA :: Int -> Integer
> partA n = read . concatMap show . take 10 . drop n $ values board

> find :: Eq a => [a] -> [a] -> Int
> find target stream = find' 0 stream
>     where find' n xs
>             | target `isPrefixOf` xs = n
>             | otherwise = find' (n + 1) $ drop 1 xs

> board :: Seq Int
> board = Seq.empty |> 3 |> 7

> values :: Seq Int -> [Int]
> values s = foldr (:) [] s ++ step 0 1 s

> step :: Int -> Int -> Seq Int -> [Int]
> step e1i e2i xs = newout ++ step (go e1i e1) (go e2i e2) xs'
>   where e1     = fromJust $ xs !? e1i
>         e2     = fromJust $ xs !? e2i
>         out    = e1 + e2
>         go i k = (i + k + 1) `mod` Seq.length xs'
>         (d,m)  = out `divMod` 10
>         newout = (if d /= 0 then (d:) else id) [m]
>         xs'    = if d == 0
>                  then xs |> m
>                  else xs |> d |> m
