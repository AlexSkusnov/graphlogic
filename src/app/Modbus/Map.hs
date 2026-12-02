{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DuplicateRecordFields #-}

module Modbus.Map where

import qualified Data.Text as T

import Types

data ModbusMap = ModbusMap
  { coils            :: [(T.Text, Int)]
  , discreteInputs   :: [(T.Text, Int)]
  , holdingRegisters :: [(T.Text, Int, Int)]
  , inputRegisters   :: [(T.Text, Int, Int)]
  } deriving (Show)

buildModbusMap :: Root -> ModbusMap

mapToCSV :: ModbusMap -> String
