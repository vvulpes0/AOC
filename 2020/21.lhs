> import Data.List (intercalate)
> import Data.Map (Map)
> import Data.Set (Set)
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> type Ingredient = String
> type Input' = ([[Ingredient]], Map String (Set Ingredient))
> type Input  = ([[Ingredient]], Map String Ingredient)

> main = do
>     input@(foods, allergens) <- parse <$> getContents
>     putStr . show $ partA input
>     putStr "\t"
>     putStrLn $ partB allergens

> partA :: Input -> Int
> partA (foods, allergens) = length $ filter (`Set.member` safe) foodcat
>     where foodcat = concat foods
>           iset = Set.fromList   foodcat
>           aset = Set.fromList $ Map.elems allergens
>           safe = iset `Set.difference` aset

> partB :: Map String Ingredient -> String
> partB = intercalate "," . Map.elems

> finalize :: Ord a => Map a (Set Ingredient) -> Map a Ingredient
> finalize m
>     | Map.null m = Map.empty
>     | otherwise  = mdone `Map.union` finalize mrest
>     where (done, rest) = Map.partition ((== 1) . Set.size) m
>           mdone        = Set.findMin <$> done
>           handled      = Set.fromList $ Map.elems mdone
>           mrest        = (`Set.difference` handled) <$> rest

> parse :: String -> Input
> parse = fmap finalize . foldr parseLine ([], Map.empty) . lines

> parseLine :: String -> Input' -> Input'
> parseLine s (ings, m) = (ingredients : ings, Map.unions [m', m, m''])
>     where (xs, as)    = filter (`notElem` "(,)") <$> break (== '(') s
>           ingredients = words xs
>           allergens   = drop 1 $ words as
>           iset        = Set.fromList ingredients
>           aset        = Set.fromList allergens
>           m'          = Set.intersection iset <$> Map.restrictKeys m aset
>           m''         = Map.fromSet (const iset) aset
