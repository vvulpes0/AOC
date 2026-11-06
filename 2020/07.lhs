> import Data.Map (Map)
> import Data.Set (Set)
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> main = do
>   input <- parse <$> getContents
>   putStr . show $ partA ((Set.fromList . map snd) <$> input)
>   putStr "\t"
>   print $ partB input

> partA :: Map String (Set String) -> Integer
> partA m = toInteger . Map.size
>         . Map.filter ("shiny gold" `elem`)
>         $ fixpoint step m
>     where step m = Map.unionWith Set.union m
>                  $ Map.map (\s -> Set.unions . Map.elems
>                                 $ Map.restrictKeys m s) m

> partB :: Map String [(Integer, String)] -> Integer
> partB m = maybe (-1) id $ tally m Map.empty Map.!? "shiny gold"

> tally :: Map String [(Integer, String)] -> Map String Integer -> Map String Integer
> tally m n
>     | Map.null m = n
>     | otherwise = tally (m `Map.difference` available) (n `Map.union` newn)
>     where available = Map.filter (allPresentIn n) m
>           newn = count n <$> available

> count :: Map String Integer -> [(Integer, String)] -> Integer
> count _ [] = 0
> count m ((i, s):xs) = maybe 0 (\x -> i*(x+1)) (m Map.!? s) + count m xs

> allPresentIn :: Map String Integer -> [(Integer, String)] -> Bool
> allPresentIn m xs = Map.size (Map.restrictKeys m s) == Set.size s
>     where s = Set.fromList (map snd xs)

> fixpoint :: Eq a => (a -> a) -> a -> a
> fixpoint f x = fst $ until (uncurry (==)) (\(_,b) -> (b, f b)) (x, f x)

> parse :: String -> Map String [(Integer, String)]
> parse = Map.fromList . map parseLine . lines

> parseLine :: String -> (String, [(Integer, String)])
> parseLine line = (color, contents)
>     where (target:rest:_) = splitOn " contain " line
>           color = unwords . init $ words target
>           contents = if "no" `isPrefixOf` rest
>                      then []
>                      else map f (splitOn ", " rest)
>           f desc = let (w:r) = words desc
>                    in (read w, unwords $ init r)

> isPrefixOf :: Eq a => [a] -> [a] -> Bool
> x `isPrefixOf` y = zipWith const y x == x

> splitOn :: Eq a => [a] -> [a] -> [[a]]
> splitOn _ [] = [[]]
> splitOn delim list@(x:xs)
>     | delim `isPrefixOf` list
>         = [] : splitOn delim (drop (length delim) list)
>     | otherwise = case splitOn delim xs of
>                     (a:as) -> (x:a) : as
>                     _      -> [[x]]
