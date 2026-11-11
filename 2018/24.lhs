> import Control.Monad (join)
> import Data.Bifunctor (bimap)
> import Data.IntMap (IntMap, (!), (!?))
> import Data.List (delete, sort, sortBy)
> import Data.Ord (comparing)
> import Data.Set (Set)
> import Data.Semigroup (Max(..), Arg(..))
> import qualified Data.IntMap as IM
> import qualified Data.Set as Set

> main = do
>   (reindeer,infection) <- parse <$> getContents
>   putStr . show $ partA reindeer infection
>   putStr "\t"
>   print $ partB reindeer infection

> partA :: Army -> Army -> Integer
> partA a1 a2 = f . dropWhile alive $ iterate (uncurry fight) (a1, a2)
>   where alive (p, q)   = not (null p) && not (null q)
>         f (([], gs):_) = sum (map quantity gs)
>         f ((gs, []):_) = sum (map quantity gs)
>         f _            = 0

> partB :: Army -> Army -> Integer
> partB a1 a2 = sum . take 1 . filter (> 0) $ map go [1..]
>   where alive (p, q) = not (null p) && not (null q)
>         iterate' f x
>           | x == f x  = [x]
>           | otherwise = x : iterate' f (f x)
>         go b = f . dropWhile alive
>              $ iterate' (uncurry fight) (map (boost b) a1, a2)
>         f (([], gs):_) = negate $ sum (map quantity gs)
>         f ((gs, []):_) = sum (map quantity gs)
>         f _            = 0

> boost :: Integer -> Group -> Group
> boost n (q,h,wk,im,(a,t),i) = (q,h,wk,im,(a+n,t),i)

> type DamageType = String
> type Quantity   = Integer
> type HP         = Integer
> type Weaknesses = Set DamageType
> type Immunities = Set DamageType
> type Attack     = (Integer, DamageType)
> type Initiative = Integer
> type Group = ( Quantity, HP, Weaknesses, Immunities, Attack, Initiative )
> type Army = [Group]

> quantity   = (\(q,_,_,_,_,_) -> q) :: Group -> Quantity
> hp         = (\(_,h,_,_,_,_) -> h) :: Group -> HP
> weaknesses = (\(_,_,w,_,_,_) -> w) :: Group -> Weaknesses
> immunities = (\(_,_,_,i,_,_) -> i) :: Group -> Immunities
> attack     = (\(_,_,_,_,a,_) -> a) :: Group -> Attack
> initiative = (\(_,_,_,_,_,i) -> i) :: Group -> Initiative

> epower :: Group -> Integer
> epower g = quantity g * fst (attack g)

> damage :: Group -> Group -> Integer
> damage attacker defender
>   | snd (attack attacker) `Set.member` immunities defender = 0
>   | snd (attack attacker) `Set.member` weaknesses defender = d * 2
>   | otherwise = d
>   where d = epower attacker

> harm :: Group -> Group -> Group
> harm attacker defender
>   = ( max 0 (quantity defender - nout), hp defender
>     , weaknesses defender, immunities defender
>     , attack defender, initiative defender )
>   where d    = damage attacker defender
>         nout = d `div` hp defender

> fight :: Army -> Army -> (Army, Army)
> fight a1 a2 = attackphase za1 za2 a1t a2t
>   where za1 = zip [0..] a1
>         za2 = zip [0..] a2
>         a1t = target za1 za2
>         a2t = target za2 za1

> target :: [(Int, Group)] -> [(Int, Group)] -> IntMap (Maybe Int)
> target army enemies
>   = IM.fromList $ target' (reverse $ sortBy (comparing f) army) enemies
>   where f (_,a) = (epower a, initiative a)
>         target' (g:gs) es
>           | null es    = (fst g, Nothing) : target' gs es
>           | fst d == 0 = (fst g, Nothing) : target' gs es
>           | otherwise  = (fst g, Just $ fst e') : target' gs (delete e' es)
>           where p e      = Arg (damage (snd g) (snd e), epower $ snd e) e
>                 Arg d e' = maximum $ map p es
>         target' _ es = []

> attackphase :: [(Int, Group)]     -> [(Int, Group)]
>             -> IntMap (Maybe Int) -> IntMap (Maybe Int)
>             -> (Army, Army)
> attackphase a1 a2 a1t a2t
>   = attack' (IM.fromList a1)  (IM.fromList a2)
>             (gather a1)       (gather a2)
>   where gather = reverse . sort . map (\(n, g) -> (initiative g, n))
>         attack' a1m a2m ((i1,n1):xs) ((i2,n2):ys)
>           | i1 > i2   = let a2m' = maybe a2m goleft ti1
>                         in attack' a1m a2m' xs ((i2,n2):ys)
>           | otherwise = let a1m' = maybe a1m goright ti2
>                         in attack' a1m' a2m ((i1,n1):xs) ys
>           where (g1, ti1) = (a1m ! n1, a1t ! n1)
>                 (g2, ti2) = (a2m ! n2, a2t ! n2)
>                 goleft  i = let t2  = a2m ! i
>                                 t2' = harm g1 t2
>                             in IM.insert i t2' a2m
>                 goright i = let t1  = a1m ! i
>                                 t1' = harm g2 t1
>                             in IM.insert i t1' a1m
>         attack' a1m a2m ((i1,n1):xs) []
>           = let a2m' = maybe a2m goleft ti1
>             in attack' a1m a2m' xs []
>           where (g1, ti1) = (a1m ! n1, a1t ! n1)
>                 goleft  i = let t2  = a2m ! i
>                                 t2' = harm g1 t2
>                             in IM.insert i t2' a2m
>         attack' a1m a2m [] ((i2,n2):ys)
>           = let a1m' = maybe a1m goright ti2
>             in attack' a1m' a2m [] ys
>           where (g2, ti2) = (a2m ! n2, a2t ! n2)
>                 goright i = let t1  = a1m ! i
>                                 t1' = harm g2 t1
>                             in IM.insert i t1' a1m
>         attack' a1m a2m [] [] = (scrub a1m, scrub a2m)
>         scrub = filter ((/= 0) . quantity) . IM.elems


> parse :: String -> (Army, Army)
> parse = join bimap (map parseline . drop 1)
>       . fmap (drop 1) . break null . lines

> parseline :: String -> Group
> parseline string = f1 $ words string
>   where f1 (w:"units":"each":"with":rest)
>           = let (h, wk, im, a, i) = f2 rest
>             in (read w, h, wk, im, a, i)
>         f2 (w:"hit":"points":rest)
>           = let (wk, im, a, i) = f3 $ unwords rest
>             in (read w, wk, im, a, i)
>         f3 str
>           | null post = let (a, i) = f4 $ words pre
>                         in (Set.empty, Set.empty, a, i)
>           | otherwise = let (a, i) = f4 $ words post
>                         in (wk, im, a, i)
>           where (pre',post) = dropWhile (== ')') <$> break (== ')') str
>                 pre = dropWhile (== '(') pre'
>                 uncomma = words . filter (/= ',')
>                 (s1,s2) = join bimap uncomma . fmap (drop 1)
>                         $ break (== ';') pre
>                 wk = case s1 of
>                        ("weak":"to":ws) -> Set.fromList ws
>                        _ -> case s2 of
>                             ("weak":"to":ws) -> Set.fromList ws
>                             _ -> Set.empty
>                 im = case s1 of
>                        ("immune":"to":ws) -> Set.fromList ws
>                        _ -> case s2 of
>                             ("immune":"to":ws) -> Set.fromList ws
>                             _ -> Set.empty
>         f4 ("with":"an":"attack":"that":"does":w:t:"damage":rest)
>           = let i = f5 rest in ((read w, t), i)
>         f5 ("at":"initiative":n:_) = read n
