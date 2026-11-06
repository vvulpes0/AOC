> data C a = a :+ a deriving (Eq, Ord, Read, Show)
> instance Num a => Num (C a) where
>     (a :+ b) + (c :+ d) = (a + c) :+ (b + d)
>     (a :+ b) * (c :+ d) = (a*c - b*d) :+ (a*d + b*c)
>     negate (a :+ b)     = negate a :+ negate b
>     fromInteger n       = fromInteger n :+ 0
>     abs (a :+ b)        = (abs a + abs b) :+ 0
>     signum _            = error "unimplemented"

> data Dir = N | S | E | W deriving (Eq, Ord, Read, Show)
> -- State: A direction, A position, B position, B waypoint-offset
> type State = (Dir, C Integer, C Integer, C Integer)
> type Action = State -> State
> type Command = Integer -> Action

> main = do
>     actions <- parse <$> getContents
>     let (_, a :+ b, x :+ y, _) = foldl (flip ($)) (E, 0, 0, 10 :+ 1) actions
>     putStr . show $ (abs a + abs b)
>     putStr "\t"
>     print $ (abs x + abs y)

> parse :: String -> [Action]
> parse = map parseLine . lines
>     where parseLine ('N':xs) = north   (read xs)
>           parseLine ('S':xs) = south   (read xs)
>           parseLine ('E':xs) = east    (read xs)
>           parseLine ('W':xs) = west    (read xs)
>           parseLine ('L':xs) = left    (read xs)
>           parseLine ('R':xs) = right   (read xs)
>           parseLine ('F':xs) = forward (read xs)
>           parseLine _        = error "bad command"

> vec :: Dir -> C Integer
> vec N = (0 :+ 1)
> vec E = (1 :+ 0)
> vec S = negate $ vec N
> vec W = negate $ vec E

> unvec :: C Integer -> Dir
> unvec (x :+ y)
>   | x > 0     = E
>   | x < 0     = W
>   | y > 0     = N
>   | otherwise = S

> scale :: Num a => a -> C a -> C a
> scale k v = (k :+ 0) * v

> ccw, cw :: Integer -> Dir -> Dir
> ccw n d = unvec ((vec d) * (0 :+   1 )^n)
> cw  n d = unvec ((vec d) * (0 :+ (-1))^n)

> left, right, forward, north, south, east, west :: Command
> left  n (dir, a, b, w) = (ccw amount dir, a, b, w * (0 :+   1 )^amount)
>      where amount = n `div` 90
> right n (dir, a, b, w) = (cw  amount dir, a, b, w * (0 :+ (-1))^amount)
>      where amount = n `div` 90

> forward n (d, a, b, w) = (d, a + scale n (vec d), b + scale n w, w)

> north n (d, a, b, w) = (d, a + scale n (vec N), b, w + scale n (vec N))
> south n (d, a, b, w) = (d, a + scale n (vec S), b, w + scale n (vec S))
> east  n (d, a, b, w) = (d, a + scale n (vec E), b, w + scale n (vec E))
> west  n (d, a, b, w) = (d, a + scale n (vec W), b, w + scale n (vec W))
