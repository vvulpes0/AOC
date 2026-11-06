> import Data.Bits ((.&.), (.|.))
> import Data.Map (Map, elems, insert)
> import Data.List (foldl')
> import qualified Data.Map as Map

> type Mask = Integer -> Integer
> type Machine  = (Mask,   Map Integer Integer)
> type MachineB = (String, Map Integer Integer)

> main = do
>     program <- lines <$> getContents
>     putStr . show $ partA program
>     putStr "\t"
>     print $ partB program

> partA :: [String] -> Integer
> partA program = sum . elems . snd
>               $ foldl' (flip runInstructionA) start program
>     where start = (error "no mask", Map.empty)

> partB :: [String] -> Integer
> partB program = sum . elems . snd
>               $ foldl' (flip runInstructionB) start program
>     where start = (error "no mask", Map.empty)

> runInstructionA :: String -> Machine -> Machine
> runInstructionA s@('m':'a':_) (mask, mem)
>   = case words s of
>       [_,"=",mstr] -> (makeMask mstr, mem)
>       _ -> error "bad mask instruction"
> runInstructionA s@('m':'e':_) (mask, mem)
>   = case words (replace "[]" ' ' s) of
>       [_,loc,"=",val] -> (mask, insert (read loc) (mask $ read val) mem)
>       _ -> error "bad mem instruction"
> runInstructionA _ _ = error "bad instruction"

> runInstructionB :: String -> MachineB -> MachineB
> runInstructionB s@('m':'a':_) (mask, mem)
>   = case words s of
>       [_,"=",mstr] -> (reverse mstr, mem)
>       _ -> error "bad mask instruction"
> runInstructionB s@('m':'e':_) (mask, mem)
>   = case words (replace "[]" ' ' s) of
>       [_,loc,"=",val] -> (mask, foldr (\k -> insert k (read val)) mem . splatNum mask $ read loc)
>       _ -> error "bad mem instruction"
> runInstructionB _ _ = error "bad instruction"

> makeMask :: String -> Mask
> makeMask s = (`mod` (2^36)) . forceOne . forceZero
>     where forceOne  = (.|. read ("0b" ++ replace "X" '0' s))
>           forceZero = (.&. read ("0b" ++ replace "X" '1' s))

> replace :: String -> Char -> String -> String
> replace x y xs = map (\z -> if z `elem` x then y else z) xs

> splatNum :: String -> Integer -> [Integer]
> splatNum [] k = [k]
> splatNum (x:xs) k = fk x <*> ((*2) <$> splatNum xs d)
>     where (d,m) = k `divMod` 2
>           fk '0' = [(+m)]
>           fk '1' = [(+1)]
>           fk 'X' = [(+0),(+1)]
>           fk _   = error "bad mask"
