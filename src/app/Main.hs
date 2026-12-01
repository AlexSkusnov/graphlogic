{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE DisambiguateRecordFields #-}

module Main where

import qualified Data.Text as T
import System.Environment (getArgs)
import System.FilePath (takeFileName, takeBaseName)

import JsonIO (readJson)
import Types
import Web.Server (runServer)

updateRootName :: FilePath -> Root -> Root

main :: IO ()

withJson :: FilePath -> (Root -> IO ()) -> IO ()

startServer :: FilePath -> Root -> IO ()

initialProject :: Root
