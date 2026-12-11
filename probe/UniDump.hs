-- probe/UniDump.hs: what GHC's base and text know of each code point, as
-- data for probe/UniGen.bend (Bend has no copy of Unicode's tables; the
-- Haskell libraries a port answers like are the source):
--
--   R lo hi k     the code points lo..hi (decimal) are all of class k:
--                 1 a letter (isLetter), 2 a mark (isMark), 3 a number
--                 (isNumber), 0 none of these
--   T c d..       Data.Text's toTitle of c alone is d.. where it is not its
--                 toUpper
--   F c d..       Data.Text's toCaseFold of c alone is d.. where it is not
--                 its toLower
--
--   runghc probe/UniDump.hs > probe/uni.txt   (GHC 9.10.3, text 2.1.3)
import           Data.Char    (chr, isLetter, isMark, isNumber, ord)
import           Data.List    (groupBy)
import qualified Data.Text    as T

cls :: Int -> Int
cls n
  | isLetter c = 1
  | isMark c = 2
  | isNumber c = 3
  | otherwise = 0
  where c = chr n

main :: IO ()
main = do
  let runs = groupBy (\a b -> snd a == snd b) [(n, cls n) | n <- [0 .. 0x10FFFF]]
  mapM_ run runs
  mapM_ (\n -> let s = T.singleton (chr n)
                   t = T.toTitle s
               in if t /= T.toUpper s
                    then putStrLn (unwords ("T" : show n : map (show . ord) (T.unpack t)))
                    else pure ())
        [0 .. 0x10FFFF]
  mapM_ (\n -> let s = T.singleton (chr n)
                   f = T.toCaseFold s
               in if f /= T.toLower s
                    then putStrLn (unwords ("F" : show n : map (show . ord) (T.unpack f)))
                    else pure ())
        [0 .. 0x10FFFF]

run :: [(Int, Int)] -> IO ()
run r@((lo, k) : _) = putStrLn (unwords ["R", show lo, show (fst (last r)), show k])
run [] = pure ()
