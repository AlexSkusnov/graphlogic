{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE DisambiguateRecordFields #-}
{-# LANGUAGE DeriveGeneric #-}

module ST.Validate
  ( ValidationError(..)
  , validateModel
  ) where

import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Set as Set
import Data.Maybe (catMaybes, mapMaybe)
import Data.List (find)
import Data.Aeson (ToJSON, FromJSON)
import GHC.Generics (Generic)

import ST.Eval
import ST.Parser (parseExpr, parseStmts)
import ST.Types (Stmt(..))
import Types

data ValidationError = ValidationError
  { errState :: Text
  , errField :: Text
  , errMsg   :: Text
  } deriving (Show, Generic)

instance ToJSON ValidationError
instance FromJSON ValidationError

toMockVal :: Text -> Value

isPrimitive :: Text -> Bool

validateModel :: Root -> [ValidationError]

firstJust :: [Maybe a] -> Maybe a
