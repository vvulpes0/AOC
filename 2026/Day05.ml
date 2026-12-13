module IntSet = Set.Make(Int)

let power a b =
  let rec aux acc x = function
    | 0 -> acc
    | 1 -> acc*x
    | n -> if n mod 2 = 0 then
             (aux[@tail_call]) acc (x*x) (n/2)
           else
             (aux[@tail_call]) (acc*x) (x*x) (n/2)
  in aux 1 a b

let append n x = 10*x + n
let replace a b =
  let rec aux i acc n =
    let q = n / 10 in
    let r = n mod 10 in
    let next = acc + (if r = a then b else r)*power 10 i in
    if q = 0 then next else (aux[@tail_call]) (i + 1) next q
  in aux 0 0
let octal =
  let rec aux i acc n =
    let q = n / 8 in
    let r = n mod 8 in
    let next = acc + r*power 10 i in
    if q = 0 then next else (aux[@tail_call]) (i + 1) next q
  in aux 0 0
let backspace n = n / 10

let[@tail_mod_cons] rec numbers string =
  let is_nondigit x = not @@ Char.Ascii.is_digit x in
  let (_, r) = String.cut_first_while is_nondigit string in
  let (digits, rest) = String.cut_first_while Char.Ascii.is_digit r in
  if String.is_empty digits then
    []
  else
    int_of_string digits :: (numbers[@tail_call]) rest

let button string =
  match numbers string with
    | [x; y] -> replace x y
    | [] -> if string = "[oct]" then octal else backspace
    | [x] -> if String.contains string '*' then
               (fun a -> a*x)
             else if String.contains string '/' then
               (fun a -> a/x)
             else append x
    | _ -> (fun a -> a)

let input =
  stdin
  |> In_channel.input_lines
  |> String.concat ""
  |> String.split_all ~sep:" " ~drop:String.is_empty
  |> List.map button

let or_apply functions set =
  functions
  |> List.map (fun f -> IntSet.map f set)
  |> List.fold_left IntSet.union set

let part_a =
  IntSet.singleton 0
  |> or_apply input
  |> or_apply input
  |> or_apply input
  |> IntSet.to_list
  |> List.fold_left ( + ) 0

let part_b =
  let rec fix set =
    let next = set |> or_apply input |> IntSet.filter ((>) 10000) in
    if IntSet.cardinal set = IntSet.cardinal next then
      set
    else
      (fix[@tail_call]) next
  in IntSet.singleton 0 |> fix |> IntSet.to_list |> List.fold_left ( + ) 0

let () =
  print_int part_a;
  print_string "\t";
  print_int part_b;
  print_endline ""
