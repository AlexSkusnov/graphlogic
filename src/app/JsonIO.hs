module JsonIO where

import Data.Aeson
import qualified Data.ByteString.Lazy as BL
import Types

readJson :: FilePath -> IO (Either String Root)
readJson path = do
  content <- BL.readFile path
  return $ eitherDecode content