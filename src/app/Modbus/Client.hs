{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Modbus.Client (startModbusClients) where

import Network.Socket
import Network.Socket.ByteString (recv, sendAll)
import qualified Data.ByteString as BS
import qualified Data.ByteString.Builder as BB
import qualified Data.ByteString.Lazy as LBS
import qualified Data.Text as T
import qualified Data.Map.Strict as Map
import Data.Maybe (fromMaybe)
import Data.Word (Word8, Word16, Word32)
import Data.Bits (shiftL, (.|.), (.&.))
import GHC.Float (castFloatToWord32, castWord32ToFloat)
import Control.Concurrent.STM
import Control.Concurrent (forkIO, threadDelay)
import Control.Monad (forever, forM_, when)
import Control.Exception (try, SomeException, bracket)
import System.Timeout (timeout)

import Runtime.Engine
import Types

startModbusClients :: TVar PlcState -> IO ()

clientLoop :: TVar PlcState -> IONode -> IO ()

createConn :: AddrInfo -> IO Socket

updateDeviceStatus :: TVar PlcState -> T.Text -> T.Text -> Bool -> T.Text -> IO ()

pollDevice :: Socket -> TVar PlcState -> IODevice -> IO ()

flattenTags :: [IOTreeNode] -> [IOTreeNode]

updateEnv :: TVar PlcState -> T.Text -> Value -> IO ()

sendMBAP :: Socket -> Word8 -> Word16 -> BS.ByteString -> IO (Either T.Text BS.ByteString)

readTag :: Socket -> Int -> IORegion -> T.Text -> Int -> IO (Either T.Text Value)

writeTag :: Socket -> Int -> IORegion -> Int -> Value -> IO (Either T.Text ())
