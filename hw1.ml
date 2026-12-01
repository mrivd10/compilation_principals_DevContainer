(* hw1.ml
 * Natural numbers in Jelly notation
 *
 * Programmer: Mayer Goldberg Dvir Margaglit, 2027
 *)

#use "/home/gmayer/work/lang/ocaml/pc.ml";;

exception X_not_yet_implemented of string;;

module type JELLY = sig
  val nt_number : int PC.parser
  val jelly : string -> int
end;; (* of module type JELLY *)

module Jelly : JELLY = struct

  open PC;;

  let nt_number s =
    raise (X_not_yet_implemented
             "Do your homework already!");;

  let nt_only_number =
    let nt1 = star nt_whitespace in
    let nt1 = caten nt1 (caten nt_number (caten nt1 nt_end_of_input)) in
    let nt1 = pack nt1 (fun (_, (n, _)) -> n) in
    nt1;;

  exception X_reading_the_number_failed of string;;

  let jelly string =
    try (nt_only_number string 0).found
    with X_no_match -> raise (X_reading_the_number_failed string);;

end;; (* of struct Jelly *)