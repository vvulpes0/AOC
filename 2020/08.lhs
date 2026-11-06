> main = do
>     input <- parse <$> getContents
>     putStr . show $ partA input
>     putStr "\t"
>     print $ partB input

> partA :: [Instruction] -> Integer
> partA = (\(_, _, a) -> a) . run

> partB :: [Instruction] -> Integer
> partB = maybe 0 id . zipB []

> zipB :: [Instruction] -> [Instruction] -> Maybe Integer
> zipB _ [] = Nothing
> zipB past (i@("acc", n):xs) = zipB (i:past) xs
> zipB past (i@("nop", n):xs)
>   = case run (rewind past (("jmp", n):xs)) of
>       (_, [], a) -> Just a
>       _          -> zipB (i:past) xs
> zipB past (i@("jmp", n):xs)
>   = case run (rewind past (("nop", n):xs)) of
>       (_, [], a) -> Just a
>       _          -> zipB (i:past) xs

> run :: [Instruction] -> State
> run instrs = until stop advance ([], map (\x -> (x, False)) instrs, 0)
>     where stop (_, [], _)= True
>           stop (_, (_, True):_, _) = True
>           stop _ = False

> type Instruction = (String, Integer)
> type State = ([(Instruction, Bool)], [(Instruction, Bool)], Integer)

> advance :: State -> State
> advance (past, (("acc",n), _):xs, acc)
>   = ( (("acc", n), True) : past, xs, acc + n )
> advance (past, (("jmp",n), _):xs, acc)
>   = let (as, bs) = zipper past ((("jmp",n), True):xs) (fromIntegral n)
>     in (as, bs, acc)
> advance (past, (("nop",n), _):xs, acc)
>   = ( (("nop", n), True) : past, xs, acc )

> rewind :: [a] -> [a] -> [a]
> rewind xs ys = reverse xs ++ ys

> zipper :: [a] -> [a] -> Int -> ([a], [a])
> zipper xs ys n
>   | n == 0    = (xs, ys)
>   | n > 0     = (reverse (take n ys) ++ xs, drop n ys)
>   | otherwise = (drop (-n) xs, reverse (take (-n) xs) ++ ys)

> parse :: String -> [Instruction]
> parse = map parseLine . lines
> parseLine :: String -> (String, Integer)
> parseLine xs = (w, read (filter (/= '+') i))
>     where w:i:_ = words xs
