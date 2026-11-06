> import Data.Char (isDigit)
> import Data.List (isPrefixOf, transpose)
> import Data.Map (Map, elems)
> import qualified Data.Map as Map

> type Range = (Integer, Integer)
> type Input = (Map String [Range], [Integer], [[Integer]])

> main = do
>   input <- parse <$> getContents
>   let (m, y, n) = input
>   putStr . show $ partA input
>   putStr "\t"
>   print $ partB input


> partA :: Input -> Integer
> partA (m, _, n) = sum $ filter (\v -> not $ any (contains v) ranges) values
>     where ranges = concat $ elems m
>           values = concat n

> partB :: Input -> Integer
> partB (m, t, n) = product . map snd . filter ((`elem` departures) . fst)
>                 $ zip [0..] t
>     where ranges     = concat $ elems m
>           tickets    = filter (all (\v -> any (contains v) ranges)) n
>           labels     = label m (zip [0..] $ transpose tickets)
>           departures = map snd . filter (("departure" `isPrefixOf`) . fst)
>                      $ Map.assocs labels

> label :: Map String [Range] -> [(Int, [Integer])] -> Map String Int
> label m cs
>   | Map.null m = Map.empty
>   | null sfs   = error "no singleFielders"
>   | otherwise  = m' `Map.union`
>                  label (Map.withoutKeys m (Map.keysSet m'))
>                        (filter (\c -> fst c `notElem` Map.elems m') cs)
>   where allvalid (_,xs) rs = all (\x -> any (contains x) rs) xs
>         potentials = map (\c -> (Map.filter (allvalid c) m, c)) cs
>         singleFielders = filter ((== 1) . Map.size . fst) potentials
>         sfs = concatMap (\(x,c) -> (, fst c) <$> Map.keys x) singleFielders
>         m' = Map.fromList sfs

> contains :: Integer -> Range -> Bool
> contains x (a,z) = a <= x && x <= z

> parse :: String -> Input
> parse input = (Map.fromList $ map parseField fields, ticket, nearby)
>     where xs = lines input
>           (fields, (_, xss)) = span null <$> break null xs
>           (yourblock, (_, nearblock)) = span null <$> break null xss
>           ticket = read ('[' : (unlines $ drop 1 yourblock) ++ "]")
>           nearby = map (read . ('[':) . (++"]")) $ drop 1 nearblock

> parseField :: String -> (String, [Range])
> parseField s = (name, map getr ws)
>     where (name, (_, rest)) = break isDigit <$> (break (== ':') s)
>           ws = let [r1,_,r2] = words rest in [r1,r2]
>           getr r = let (x, y) = drop 1 <$> (break (== '-') r)
>                    in (read x, read y)
