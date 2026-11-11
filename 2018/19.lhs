> import Data.Bits ((.&.), (.|.))
> import Data.IntMap (IntMap, (!), (!?), insert)
> import Data.Set (Set)
> import qualified Data.IntMap as IM
> import qualified Data.Set as Set

> type State = IntMap Int
> type BaseInstruction = Int -> Int -> Int -> State -> State
> type Instruction = (State -> State)
> type Machine = (Int, State)
> type Program = IntMap Instruction

> main = do
>   (program, machine) <- parse <$> getContents
>   putStr . show $ partA program machine
>   putStr "\t"
>   print $ partB program machine

> partA :: Program -> Machine -> Int
> partA program machine = runmeaning $ getInput program machine

> partB :: Program -> Machine -> Int
> partB program (ip,q) = runmeaning $ getInput program (ip, IM.insert 0 1 q)

> runmeaning :: Int -> Int
> runmeaning = product . map sigma . factor

> run :: Program -> Machine -> Machine
> run p m@(ip, q)
>   = case p !? addr of
>       Just f -> run p ((inc . f) <$> m)
>       _      -> m
>   where addr = q ! ip
>         inc  = IM.update (\v -> Just (v + 1)) ip

> getInput :: Program -> Machine -> Int
> getInput p m@(ip, q)
>   | q ! ip == 1 = q ! 3 -- r3 here, might vary
>   | otherwise = case p !? addr of
>                   Just f -> getInput p ((inc . f) <$> m)
>                   _      -> error "halted already?"
>   where addr = q ! ip
>         inc  = IM.update (\v -> Just (v + 1)) ip

> parse :: String -> (Program, Machine)
> parse input
>   = ( IM.fromDistinctAscList . zip [0..] $ map (parseLine . words) rest
>     , (ip, IM.fromList $ map (,0) [0..5]) )
>   where (ipline,rest) = splitAt 1 $ lines input
>         ip    = read . unwords . drop 1 . words $ concat ipline

> parseLine :: [String] -> Instruction
> parseLine ["addr",a,b,c] = addr (read a) (read b) (read c)
> parseLine ["addi",a,b,c] = addi (read a) (read b) (read c)
> parseLine ["mulr",a,b,c] = mulr (read a) (read b) (read c)
> parseLine ["muli",a,b,c] = muli (read a) (read b) (read c)
> parseLine ["banr",a,b,c] = banr (read a) (read b) (read c)
> parseLine ["bani",a,b,c] = bani (read a) (read b) (read c)
> parseLine ["borr",a,b,c] = borr (read a) (read b) (read c)
> parseLine ["bori",a,b,c] = bori (read a) (read b) (read c)
> parseLine ["setr",a,b,c] = setr (read a) (read b) (read c)
> parseLine ["seti",a,b,c] = seti (read a) (read b) (read c)
> parseLine ["gtir",a,b,c] = gtir (read a) (read b) (read c)
> parseLine ["gtri",a,b,c] = gtri (read a) (read b) (read c)
> parseLine ["gtrr",a,b,c] = gtrr (read a) (read b) (read c)
> parseLine ["eqir",a,b,c] = eqir (read a) (read b) (read c)
> parseLine ["eqri",a,b,c] = eqri (read a) (read b) (read c)
> parseLine ["eqrr",a,b,c] = eqrr (read a) (read b) (read c)

> instructions :: [BaseInstruction]
> instructions =
>   [ addr, addi
>   , mulr, muli
>   , banr, bani
>   , borr, bori
>   , setr, seti
>   , gtir, gtri, gtrr
>   , eqir, eqri, eqrr ]
> addr, addi :: BaseInstruction
> addr a b c s = insert c (s!a + s!b) s
> addi a b c s = insert c (s!a + b) s
> mulr, muli :: BaseInstruction
> mulr a b c s = insert c (s!a * s!b) s
> muli a b c s = insert c (s!a * b) s
> banr, bani :: BaseInstruction
> banr a b c s = insert c (s!a .&. s!b) s
> bani a b c s = insert c (s!a .&. b) s
> borr, bori :: BaseInstruction
> borr a b c s = insert c (s!a .|. s!b) s
> bori a b c s = insert c (s!a .|. b) s
> setr, seti :: BaseInstruction
> setr a _ c s = insert c (s!a) s
> seti a _ c s = insert c a s
> gtir, gtri, gtrr :: BaseInstruction
> gtir a b c s = insert c (fromEnum (a > s!b)) s
> gtri a b c s = insert c (fromEnum (s!a > b)) s
> gtrr a b c s = insert c (fromEnum (s!a > s!b)) s
> eqir, eqri, eqrr :: BaseInstruction
> eqir a b c s = insert c (fromEnum (a == s!b)) s
> eqri a b c s = insert c (fromEnum (s!a == b)) s
> eqrr a b c s = insert c (fromEnum (s!a == s!b)) s

> factor :: Int -> [(Int,Int)]
> factor 0 = []
> factor 1 = []
> factor num = factor' 1 2 num
>   where factor' e p n
>           | m == 0    = factor' (e + 1) p d
>           | e /= 1    = (p, e - 1) : factor n
>           | otherwise = factor' 1 (p + 1) n
>           where (d,m) = n `divMod` p
> sigma :: (Int, Int) -> Int
> sigma (p, e) = (p^(e + 1) - 1) `div` (p - 1)
