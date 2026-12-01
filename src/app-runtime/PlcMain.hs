{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DuplicateRecordFields #-}

module Main where

import Control.Concurrent (forkIO, threadDelay)
import Control.Concurrent.STM
import Data.List (isSuffixOf, sortBy)
import Data.Ord (comparing)
import qualified Data.Text as T
import System.Environment (getArgs)
import System.Directory (listDirectory, getModificationTime)
import System.IO (hSetEncoding, utf8, stdout, stderr)

import JsonIO (readJson)
import Modbus.Client (startModbusClients)
import Modbus.Server (runModbusServer)
import Runtime.Engine
import Runtime.SocketServer (startSocketServer)
import Types

main :: IO ()

loadAndStart :: FilePath -> IO ()

startRuntime :: Root -> IO ()

-- | Минимальный проект для первого запуска без файла
emptyRoot :: Root
