> import Data.IntSet (IntSet, findMin)
> import qualified Data.IntSet as IntSet

> type Rules  = IntSet
> type Plants = IntSet
> type State  = (Plants, Plants)

> main = do
>   (rules, plants) <- parse <$> getContents
>   putStr . show $ partA rules plants
>   putStr "\t"
>   print $ partB rules plants

> partA :: Rules -> Plants -> Int
> partA rules plants = sum . IntSet.toList . snd
>                    $ apply 20 (step rules) (plants, plants)

> partB :: Rules -> Plants -> Integer
> partB rules plants = v1 + (50000000000 - n)*(v2 - v1)
>     where value      = toInteger . sum . IntSet.toList . snd
>           (n, state) = findCycle rules plants
>           v1         = value state
>           v2         = value $ step rules state

> findCycle :: Rules -> Plants -> (Integer, State)
> findCycle rules plants = go $ until stop advance base
>     where base = (0, (plants, plants), step rules (plants, plants))
>           advance (n, _, b) = (n + 1, b, step rules b)
>           stop (_, a, b) = shifted a == shifted b
>           shifted (_, xs) = IntSet.mapMonotonic (subtract $ findMin xs) xs
>           go (n, a, _) = (toInteger n, a)

> step :: Rules -> State -> State
> step rules (changed, plants) = ( IntSet.unions [turnon, turnoff]
>                                , IntSet.unions [turnon, stayon, untouched] )
>     where context p = IntSet.fromDistinctAscList [p-2, p-1, p, p+1, p+2]
>           inspect   = IntSet.foldr (\a b -> context a `IntSet.union` b)
>                       IntSet.empty changed
>           rule p    = foldr (\i v -> 2*v + fromEnum (IntSet.member i plants))
>                       0 [p+2, p+1, p, p-1, p-2]
>           turnon    = IntSet.filter (\p -> rule p `IntSet.member` rules)
>                       (inspect `IntSet.difference` plants)
>           (stayon, turnoff)
>                     = IntSet.partition (\p -> rule p `IntSet.member` rules)
>                       (inspect `IntSet.intersection` plants)
>           untouched = plants `IntSet.difference` inspect

> parse :: String -> (Rules, Plants)
> parse input = ( foldr addrule IntSet.empty rules
>               , IntSet.fromList plants )
>    where (header:[]:rules) = lines input
>          ["initial","state:",xs] = words header
>          plants = map fst . filter ((== '#') . snd) $ zip [0..] xs
>          addrule line set
>              | c == "." = set
>              | c == "#" = IntSet.insert (f 0 r) set
>              where [r, "=>", c] = words line
>                    f v ('#':w) = f (2*v + 1) w
>                    f v ('.':w) = f (2*v    ) w
>                    f v _       = v

> apply :: Int -> (a -> a) -> a -> a
> apply n f x
>   | n == 0    = x
>   | n == 1    = f x
>   | even n    = apply d (f . f)     x
>   | otherwise = apply d (f . f) $ f x
>   where d = n `div` 2
