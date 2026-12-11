-- probe/TitleDump.hs: Data.Text's toTitle on every code point, as the
-- cases probe/Title.bend checks tx.title against: each line holds 256 code
-- points (a surrogate's place a "?"), each as a word of its own, twice
-- ("cc": title cased, then lower cased in its word), and below it that
-- line's toTitle.
--
--   runghc probe/TitleDump.hs > probe/title.txt   (GHC 9.10.3, text 2.1.3)
import           Data.Char    (chr)
import qualified Data.Text    as T
import qualified Data.Text.IO as T
import           System.IO    (hSetEncoding, stdout, utf8)

line :: Int -> T.Text
line b = T.pack (concat [[' ', c, c] | n <- [b .. b + 255], let c = ch n])
  where ch n | n >= 0xD800 && n <= 0xDFFF = '?'
             | n == 10 || n == 13 = '?'
             | otherwise = chr n

main :: IO ()
main = do
  hSetEncoding stdout utf8
  mapM_ (\b -> let l = line b in T.putStrLn l >> T.putStrLn (T.toTitle l)) [0, 256 .. 0x10FFFF]
