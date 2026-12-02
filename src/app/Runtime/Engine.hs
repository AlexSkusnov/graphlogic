{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE DisambiguateRecordFields #-}

module Runtime.Engine
  ( Instance(..)
  , Runtime(..)
  , PlcState(..)
  , initRuntime
  , stepRuntime
  , getEnvValue
  , benchmarkRuntime
  , collectAllVars
  , collectAllActive
  , collectAllVarsRuntime
  , collectAllActiveRuntime
  , toInstance
  ) where

import Control.Concurrent.STM
import Data.Map.Strict (Map)
import qualified Data.Map.Strict as Map
import Data.Maybe (fromMaybe)
import Data.List (find)
import Data.Set (Set)
import qualified Data.Set as Set
import Data.Text (Text)
import qualified Data.Text as T
import Data.Time
import GHC.Clock (getMonotonicTimeNSec)

import Runtime.Compiled
import ST.Eval
import ST.Types (Stmt(..), CallArg(..), Expr(..))
import Types

type ActiveStates = Set Text
type EntryTimes = Map Text UTCTime

data Instance = Instance
  { instPou        :: POU
  , instCompiled   :: CompiledModel
  , instEnv        :: Env
  , instActive     :: ActiveStates
  , instTimes      :: EntryTimes
  , instInstances  :: Map Text Instance
  } deriving (Show)

data Runtime = Runtime
  { rtMainPou      :: POU
  , rtCompiled     :: CompiledModel
  , rtMainEnv      :: Env
  , rtMainActive   :: ActiveStates
  , rtMainTimes    :: EntryTimes
  , rtInstances    :: Map Text Instance
  , rtPrograms     :: Map Text Instance
  , rtDeviceStatus :: Map (Text, Text) (Bool, Text)
  } deriving (Show)

data PlcState = PlcState
  { psRoot    :: Root
  , psRuntime :: Runtime
  , psRunning :: Bool
  , psStatus  :: Text
  } deriving (Show)

toInstance :: Runtime -> Instance

updateFromInstance :: Instance -> Runtime -> Runtime

defaultVal :: Text -> Value

initEnvOfPou :: [Variable] -> POU -> Env

initActiveModel :: StateflowModel -> ActiveStates

initActiveState :: State -> ActiveStates

initEngineForPou :: [Variable] -> POU -> IO (Env, ActiveStates, EntryTimes)

findPou :: Root -> Text -> Maybe POU

compileOrError :: StateflowModel -> IO CompiledModel

buildSubInstances :: Root -> [Variable] -> POU -> IO (Map Text Instance)

buildInstance :: Root -> [Variable] -> POU -> IO Instance

initRuntime :: Root -> POU -> IO Runtime

-- | Копирует outputs и locals программ в глобальный Env как Prog.var
syncProgramsToEnv :: Map Text Instance -> Env -> Env

-- | Копирует глобальные переменные и входы из глобального Env в Env программ
syncEnvToPrograms :: Env -> Map Text Instance -> Map Text Instance

getEnvValue :: Env -> Text -> Value

runStmtInInstance :: Root -> Instance -> TVar (Map Text Instance) -> Double -> Stmt -> IO (Either RuntimeError Instance)

runCompiledActionInInstance :: Root -> Instance -> TVar (Map Text Instance) -> Double -> [Stmt] -> IO (Either RuntimeError Instance)

stepInstance :: Root -> Instance -> TVar (Map Text Instance) -> IO (Either RuntimeError (Instance, [Text]))

collectSubtreeNamesCompiled :: CompiledState -> [Text]

initialActiveForStateCompiled :: CompiledState -> ActiveStates

runInitEntryInstance :: Root -> Instance -> IO Instance

stepRuntime :: Root -> Runtime -> IO (Either RuntimeError (Runtime, [Text]))

benchmarkRuntime :: Int -> Root -> Runtime -> IO (Runtime, Double)

-- | Собирает переменные для POU и всех вложенных инстансов.
-- Возвращает список (путь инстанса, [(имя переменной, значение)]).
collectAllVars :: Text -> POU -> Env -> Map Text Instance -> [(Text, [(Text, String)])]

collectAllActive :: Text -> Instance -> [(Text, [Text])]

collectAllVarsRuntime :: Runtime -> [(Text, [(Text, String)])]

collectAllActiveRuntime :: Runtime -> [(Text, [Text])]
