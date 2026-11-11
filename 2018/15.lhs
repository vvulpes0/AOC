> import Control.Monad (join)
> import Data.Bifunctor (Bifunctor, bimap, first)
> import Data.Either (isLeft)
> import Data.IntMap (IntMap)
> import Data.List (sortBy)
> import Data.Map (Map)
> import Data.Ord (comparing)
> import Data.Set (Set)
> import qualified Data.IntMap as IM
> import qualified Data.Map as Map
> import qualified Data.Set as Set

> type Row    = Int
> type Column = Int
> type Coord  = (Row, Column)
> type Attack = Int
> type HP     = Int
> type Unit   = (Coord, Attack, HP)
> type Goblin = Unit
> type Elf    = Unit
> type Side a = Either a a

> coord :: (Coord, a, h) -> Coord
> coord (c, _, _) = c
> attack :: (c, Attack, h) -> Attack
> attack (_, a, _) = a
> hp :: (c, a, HP) -> HP
> hp (_, _, h) = h

> main = do
>   (open, gs, es) <- parse <$> getContents
>   putStr . show $ partA open gs es
>   putStr "\t"
>   print $ partB open gs es

> partA :: Set Coord -> Set Goblin -> Set Elf -> Integer
> partA open gs es
>   = uncurry (*) . join bimap toInteger
>   . bimap (subtract 1 . length) (sum . getHPs)
>   . join bimap (join either id <$>)
>   . break isLeft
>   . iterate step $ Right (gs, es)
>   where getHPs ((x,y):_) = fmap hp . Set.toList $ Set.union x y
>         getHPs _         = []
>         step = join either (uncurry (doRound open))

> partB :: Set Coord -> Set Goblin -> Set Elf -> Integer
> partB open gs es
>   = go . filter snd
>   $ map (\n -> (n, isElfLossless open gs $ setAttacks n es)) [0..]
>   where setAttack a (c, _, h) = (c, a, h)
>         setAttacks = Set.mapMonotonic . setAttack
>         go ((n,_):_) = partA open gs (setAttacks n es)
>         go _         = 0

> isElfLossless :: Set Coord -> Set Goblin -> Set Elf -> Bool
> isElfLossless open gs es
>   = null
>   . takeWhile lost
>   . map (join either snd)
>   . snd . break isLeft
>   . iterate step $ Right (gs, es)
>   where step = join either (uncurry (doRound open))
>         lost = (/= Set.size es) . Set.size

> doRound :: Set Coord -> Set Goblin -> Set Elf -> Side (Set Goblin, Set Elf)
> doRound open gs es = join bimap splat $ doRound' 0 open unitmap
>     where unitmap = IM.fromDistinctAscList . zip [0..]
>                   $ order (Set.toAscList gs) (Set.toAscList es)
>           unmap = Set.fromList . fmap (either id id) . IM.elems
>           splat = join bimap unmap . IM.partition isLeft

> order :: [Unit] -> [Unit] -> [Either Unit Unit]
> order (a:as) (b:bs)
>   | a <= b    = Left  a : order as (b:bs)
>   | otherwise = Right b : order (a:as) bs
> order as bs = (Left <$> as) ++ (Right <$> bs) -- one of these is empty

> doRound' :: Int -> Set Coord -> IntMap (Either Unit Unit)
>        -> Side (IntMap (Either Unit Unit))
> doRound' n open units
>   = case IM.lookupMin $ IM.filterKeys (>= n) units of
>       Just (k, u) -> let u'     = move u
>                          units' = fight u' $ IM.insert k (move u) units
>                      in if hasTarget u'
>                         then doRound' (k + 1) open units'
>                         else Left units
>       Nothing     -> Right units
>   where (gobs, elves) = join bimap unmap $ IM.partition isLeft units
>         unmap = Set.fromList . fmap (either id id) . IM.elems
>         hasTarget = not . Set.null . either (const elves) (const gobs)
>         free = open `Set.difference` Set.map coord (gobs `Set.union` elves)
>         move = let go = stepToRange free
>                in either (Left . go elves) (Right . go gobs)

> fight :: Either Unit Unit -> IntMap (Either Unit Unit)
>       -> IntMap (Either Unit Unit)
> fight unit units = case priorities of
>   (t:_) -> let t'@(n, e) = join either damage <$> t
>            in if hp e <= 0
>               then IM.delete n units
>               else IM.insert n (make e) units
>   _     -> units
>   where enemies    = IM.filter (\u -> isEnemy u && inRange u) units
>         isEnemy    = (/=) (isLeft unit) . isLeft
>         inRange e  = jec e `Set.member` neighbours (jec unit)
>         priorities = sortBy (comparing hp' `thenComparing` coord')
>                    $ IM.assocs enemies
>         jec        = join either coord
>         coord'     = jec . snd
>         hp'        = join either hp . snd
>         make e     = either (const $ Right e) (const $ Left e) unit
>         damage (c,a,h)
>                    = (c, a, h - join either attack unit)

> stepToRange :: Set Coord -> Set Unit -> Unit -> Unit
> stepToRange open targets unit@(uc, ua, uh)
>   | uc `Set.member` inrange = unit
>   | otherwise = case Set.lookupMin dests of
>       Just p -> let steps = nearest open (neighbours uc) p
>                 in case Set.lookupMin steps of
>                      Just p' -> (p', ua, uh)
>                      _       -> unit
>       _      -> unit
>   where inrange = foldr Set.union Set.empty
>                 $ Set.mapMonotonic (neighbours . coord) targets
>         dests = nearest open inrange uc

> nearest :: Set Coord -> Set Coord -> Coord -> Set Coord
> nearest a t cs = nearest' a t Set.empty (Set.singleton cs)

> nearest' :: Set Coord -> Set Coord -> Set Coord -> Set Coord -> Set Coord
> nearest' available targets closed open
>   | Set.null open = Set.empty
>   | Set.null occupiedTargets = nearest' available targets closed' open'
>   | otherwise = occupiedTargets
>   where occupiedTargets = open `Set.intersection` targets
>         closed' = closed `Set.union` open
>         open' = (`Set.difference` closed')
>               . Set.intersection available
>               . foldr Set.union Set.empty
>               $ Set.mapMonotonic neighbours open

> neighbours :: Coord -> Set Coord
> neighbours (r, c) = Set.fromDistinctAscList
>     [(r - 1, c), (r, c - 1), (r, c + 1), (r + 1, c)]

> parse :: String -> (Set Coord, Set Goblin, Set Elf)
> parse = (\(ps, (gs, es)) -> (ps, gs, es))
>       . (\m -> (Map.keysSet m, join bimap mkunits $ divide m))
>       . Map.filter (/= '#')
>       . Map.fromDistinctAscList
>       . concat
>       . zipWith (\r xs -> first (r,) <$> xs) [0..]
>       . map (zip [0..])
>       . lines
>     where mkunits = Set.mapMonotonic (, 3, 200) . Map.keysSet
>           divide  = fmap (Map.filter (== 'E')) . Map.partition (== 'G')

> thenComparing :: Ord a => (b -> b -> Ordering) -> (b -> a)
>               -> b -> b -> Ordering
> thenComparing primary f x y
>   | pxy /= EQ = pxy
>   | otherwise = comparing f x y
>   where pxy = primary x y
