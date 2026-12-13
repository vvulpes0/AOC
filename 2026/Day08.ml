let words = String.split_all ~sep:" " ~drop:String.is_empty
let last xs = List.hd @@ List.rev xs
let rev string =
  string
  |> String.to_seq
  |> List.of_seq
  |> List.rev
  |> List.to_seq
  |> String.of_seq

let parse = function
  | [x; y; z] ->
    Ok ( last @@ words x
       , int_of_string @@ last @@ words y
       , int_of_string @@ last @@ words z
       )
  | _ -> Error "bad input"

let (seed, start, length) =
  stdin |> In_channel.input_lines |> parse |> Result.get_ok

let isqrt n =
  let rec aux a b =
    let m = (a + b) / 2 in
    if      b - a < 2           then  a
    else if m lsr 32 <> 0       then  aux a m
    else if m*m > n             then  (aux[@tail_call]) a m
    else if (m + 1)*(m + 1) < n then  (aux[@tail_call]) (m + 1) b
    else                              m
  in aux 0 (n + 1)

let triangle_less_than n =
  let q = (isqrt (1 + 8*n) - 1) / 2 in
  if q*(q + 1)/2 >= n then q - 1 else q

let rec extindex n string =
  if      n < String.length string then String.get string n
  else if n = String.length string then String.get string 0
  else
    let q = triangle_less_than (n - String.length string + 1) in
    let length = String.length string + q*(q + 1)/2 in
    let offset = n - length in
    extindex (q + q - offset) string

let part_a =
  Seq.ints (start - 1)
  |> Seq.take length
  |> Seq.map (fun n -> extindex n seed)
  |> String.of_seq

let part_b =
  Seq.ints (start - 1 + 100000000000000)
  |> Seq.take length
  |> Seq.map (fun n -> extindex n seed)
  |> String.of_seq

let () =
  print_string part_a;
  print_string "\t";
  print_string part_b;
  print_endline ""
