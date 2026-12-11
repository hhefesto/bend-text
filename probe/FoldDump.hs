-- probe/FoldDump.hs: Data.Text's toCaseFold on every code point, as the
-- cases probe/Fold.bend checks tx.fold against: each line holds 256 code
-- points (a surrogate's place, and a line end's, a "?"), and below it that
-- line's toCaseFold.
--
--   runghc probe/FoldDump.hs > fold.txt   (GHC 9.10.3, text 2.1.3)
import           Data.Char    (chr)
import qualified Data.Text    as T
import qualified Data.Text.IO as T
import           System.IO    (hSetEncoding, stdout, utf8)

line :: Int -> T.Text
line b = T.pack [ch n | n <- [b .. b + 255]]
  where ch n | n >= 0xD800 && n <= 0xDFFF = '?'
             | n == 10 || n == 13 = '?'
             | otherwise = chr n

main :: IO ()
main = do
  hSetEncoding stdout utf8
  mapM_ (\b -> let l = line b in T.putStrLn l >> T.putStrLn (T.toCaseFold l)) [0, 256 .. 0x10FFFF]
