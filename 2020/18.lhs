> import Data.Char (isDigit)

> type Queue a = [a]
> type Stack a = [a]
> data Token = Value Integer | Plus | Asterisk | Open | Close
>              deriving (Eq, Ord, Read, Show)

> main = do
>   input <- (map tokenize . lines) <$> getContents
>   putStr . show $ go preca input
>   putStr "\t"
>   print $ go precb input

> go :: (Token -> Int) -> [[Token]] -> Integer
> go prec = sum . map (evalrpn . shunt prec)

> preca, precb :: Token -> Int
> preca _    = 0
> precb Plus = 10
> precb _    = 0

> evalrpn :: Queue Token -> Integer
> evalrpn q = evalrpn' q []
> evalrpn' :: Queue Token -> Stack Integer -> Integer
> evalrpn' []                 [n] = n
> evalrpn' (Value n :xs)      vs  = evalrpn' xs (n : vs)
> evalrpn' (Plus    :xs) (y:x:vs) = evalrpn' xs (x + y : vs)
> evalrpn' (Asterisk:xs) (y:x:vs) = evalrpn' xs (x * y : vs)
> evalrpn' _ _ = error "invalid rpn expression"

> shunt :: (Token -> Int) -> Queue Token -> Queue Token
> shunt prec q = shunt' prec q []
> shunt' :: (Token -> Int) -> Queue Token -> Stack Token -> Queue Token
> shunt' _    []             ops = ops
> shunt' prec (Value n : xs) ops = Value n : shunt' prec xs ops
> shunt' prec (Open    : xs) ops =           shunt' prec xs (Open:ops)
> shunt' prec (Close   : xs) ops = out  ++   shunt' prec xs rest
>     where (out, rest) = drop 1 <$> break (== Open) ops
> shunt' prec (x       : xs) ops = out  ++   shunt' prec xs (x:rest)
>     where (out, rest) = span shouldGo ops
>           shouldGo y = (y `elem` [Plus, Asterisk]) && prec y >= prec x

> -- input has no multidigit numbers
> tokenize :: String -> [Token]
> tokenize = map makeToken . filter (/= ' ')
>     where makeToken '+' = Plus
>           makeToken '*' = Asterisk
>           makeToken '(' = Open
>           makeToken ')' = Close
>           makeToken c = if isDigit c then Value (read [c])
>                         else error "bad numeric value"
