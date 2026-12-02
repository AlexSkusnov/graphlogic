{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Web.Server (runServer) where

import Control.Exception (try, SomeException)
import Web.Scotty hiding (defaultOptions)
import Data.Aeson hiding (Value)
import Data.Aeson.Types (Options(..), defaultOptions)
import Data.IORef
import Control.Monad.IO.Class (liftIO)
import GHC.Generics (Generic)
import Data.Maybe (fromMaybe)
import Data.List (find)

import Types
import Runtime.Engine
import ST.Eval (Env, RuntimeError)
import ST.Validate (ValidationError, validateModel)
import HtmlOut (generateHtml)
import qualified Data.Text as T
import qualified Data.Text.Lazy as TL
import qualified Data.Set as Set
import qualified Data.Map.Strict as Map
import Modbus.Map (buildModbusMap, mapToCSV)

data VarCmd = VarCmd { varName :: T.Text, varValue :: T.Text } deriving (Generic)
instance FromJSON VarCmd where
  parseJSON = genericParseJSON defaultOptions
    { fieldLabelModifier = \s -> case s of
        "varName"  -> "name"
        "varValue" -> "value"
        _          -> s
    }

data SimState = SimState
  { simRoot    :: Root
  , simRuntime :: Runtime    -- <--- ХРАНИМ RUNTIME
  , simStarted :: Bool
  , simErrors  :: [ValidationError]
  }

-- | Найти PLC_PRG или взять первый POU
getMainPou :: Root -> POU

runServer :: FilePath -> Root -> IO ()

-- | Сериализация Env в JSON
getEnvAsObject :: Env -> [Variable] -> POU -> [(T.Text, String)]

parseValue :: T.Text -> Maybe Value
