{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE DisambiguateRecordFields #-}

module HtmlOut (generateHtml) where

import Data.Aeson (encode)
import qualified Data.ByteString.Lazy as LBS
import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Text.Encoding as TE

import ST.Validate (ValidationError)
import Types

escapeHtml :: Text -> Text

escapeAttr :: Text -> Text

safeJson :: Text -> Text

generateHtml :: T.Text -> Root -> [ValidationError] -> Text

js :: Text

