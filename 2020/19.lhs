> import Data.List (isPrefixOf)
> import Data.Map (Map)
> import qualified Data.Map as Map

> type Element = Either String Integer

> main = do
>   (rules, ws) <- parse <$> getContents
>   putStr . show $ partA rules ws
>   putStr "\t"
>   print $ partB rules ws

> partA :: Map Integer [[Element]] -> [String] -> Int
> partA m = length . filter (any null . goany m (m Map.! 0))

> partB :: Map Integer [[Element]] -> [String] -> Int
> partB m ws = partA m' ws
>     where m' = Map.insert 8  [ [Right 42]
>                              , [Right 42, Right 8] ]
>              $ Map.insert 11 [ [Right 42, Right 31]
>                              , [Right 42, Right 11, Right 31] ] m

> goany :: Map Integer [[Element]] -> [[Element]] -> String -> [String]
> goany m options word = concatMap (\o -> go m o word) options
> go :: Map Integer [[Element]] -> [Element] -> String -> [String]
> go _ [] word = [word]
> go m (Left base : xs) word
>     = concatMap (go m xs) $ eat base word
> go m (Right state : xs) word
>     = concatMap (go m xs) $ goany m (m Map.! state) word
> eat :: String -> String -> [String]
> eat base s
>   | base `isPrefixOf` s = [drop (length base) s]
>   | otherwise           = []

> parse :: String -> (Map Integer [[Element]], [String])
> parse input = (Map.fromList $ map parseLine rules, ws)
>     where (rules, ws) = drop 1 <$> break null (lines input)

> parseLine :: String -> (Integer, [[Element]])
> parseLine s = (read state, map makeOption options)
>     where (state,rest) = drop 1 <$> break (== ':') s
>           options = splitOn "|" $ words rest
>           makeOption = map interpret
>           interpret ('"':xs) = Left (init xs)
>           interpret xs = Right (read xs)

> splitOn :: Eq a => a -> [a] -> [[a]]
> splitOn _ [] = []
> splitOn a xs = out : splitOn a rest
>     where (out, rest) = drop 1 <$> break (== a) xs
