{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE DeriveGeneric #-}

module Runtime.SocketServer (startSocketServer) where

import Control.Concurrent (forkIO, threadDelay)
import Control.Monad (forever, forM_)
import Control.Concurrent.STM
import Control.Exception (try, catch, SomeException)
import Data.Aeson
import Data.Aeson.Types (Parser)
import Control.Monad (when)
import qualified Data.ByteString.Lazy as LBS
import Data.List (isSuffixOf)
import qualified Data.Map.Strict as Map
import qualified Data.Text as T
import qualified Data.Text.Encoding as TE
import qualified Data.Text.Lazy as TL
import qualified Data.Set as Set
import Network.HTTP.Types (status404)
import Network.Wai
import Network.Wai.Handler.Warp (run)
import Network.Wai.Handler.WebSockets (websocketsOr)
import Network.WebSockets
import GHC.Generics
import System.Directory (listDirectory, removeFile)

import Types
import Runtime.Engine
import ST.Eval (Env)

data WSCommand
  = CmdStart
  | CmdStop
  | CmdDownload Root
  deriving (Show, Generic)

instance FromJSON WSCommand where
  parseJSON = withObject "WSCommand" $ \v -> do
    action <- v .: "action" :: Parser T.Text
    case T.toCaseFold action of
      "start"    -> return CmdStart
      "stop"     -> return CmdStop
      "download" -> CmdDownload <$> v .: "root"
      _          -> fail "Unknown action"

startSocketServer :: TVar PlcState -> IO ()

getEnvVars :: Env -> [Variable] -> POU -> [(T.Text, String)]

wsApp :: TVar PlcState -> TVar [(Int, Connection)] -> TVar Int -> ServerApp

handleCommand :: TVar PlcState -> WSCommand -> IO ()

notFoundApp :: Application
