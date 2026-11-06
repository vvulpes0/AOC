> import Data.Set (Set)
> import qualified Data.Set as Set

> type Discard = [Integer]
> type Deck    = [Integer]
> type Player = (Discard, Deck)

> main = do
>   (p1, p2) <- parse <$> getContents
>   putStr . show $ partA p1 p2
>   putStr "\t"
>   print $ partB p1 p2

> partA :: Deck -> Deck -> Integer
> partA p1 p2 = score $ play ([], p1) ([], p2)

> partB :: Deck -> Deck -> Integer
> partB p1 p2 = either score score . snd
>             $ recursiveCombat Set.empty ([], p1) ([], p2)

> score :: Deck -> Integer
> score = sum . zipWith (*) [1..] . reverse

> play :: Player -> Player -> Deck
> play (xs,(a:as)) (ys,(b:bs))
>   | a > b     = play (b:a:xs, as) (    ys, bs)
>   | otherwise = play (    xs, as) (a:b:ys, bs)
> play ([], []) (ys, bs) = bs ++ reverse ys
> play (xs, as) ([], []) = as ++ reverse xs
> play (as, []) bs = play ([], reverse as) bs
> play as (bs, []) = play as ([], reverse bs)

> parse :: String -> (Deck, Deck)
> parse s = (go p1, go p2)
>     where (p1, p2) = drop 1 <$> break null (lines s)
>           go       = map read . drop 1

> recursiveCombat :: Set (Deck, Deck) -> Player -> Player
>                 -> (Set (Deck, Deck), Either Deck Deck)
> recursiveCombat seen (d1,p1) (d2,p2)
>     | (p1deck, p2deck) `Set.member` seen = (seen, Left p1deck)
>     | otherwise = case p1deck of
>                     (a:as) -> case p2deck of
>                                (b:bs) -> f a as b bs
>                                _      -> (seen, Left p1deck)
>                     _      -> (seen, Right p2deck)
>     where p1deck = p1 ++ reverse d1
>           p2deck = p2 ++ reverse d2
>           f a as b bs
>             | fromIntegral a <= length as && fromIntegral b <= length bs
>               = either
>                 (\_    -> recursiveCombat seen' ([b,a],as) ([],bs))
>                 (\_    -> recursiveCombat seen' ([],as) ([a,b],bs))
>                 subgame
>             | a > b     = recursiveCombat seen' ([b,a],as) ([],bs)
>             | otherwise = recursiveCombat seen' ([], as) ([a,b],bs)
>             where grab n xs    = take (fromIntegral n) xs
>                   seen'        = Set.insert (p1deck, p2deck) seen
>                   (_, subgame) = recursiveCombat Set.empty
>                                  ([],grab a as) ([],grab b bs)
