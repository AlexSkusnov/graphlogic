{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DuplicateRecordFields #-}

module Runtime.Compiled where

import Data.Text (Text)
import qualified Data.Text as T

import ST.Types
import ST.Parser (parseExpr, parseStmts)
import Types

data CompiledActions = CompiledActions
  { caEntry  :: [Stmt]
  , caDuring :: [Stmt]
  , caExit   :: [Stmt]
  } deriving (Show)

data CompiledTransition = CompiledTransition
  { ctCondAst      :: Maybe Expr
  , ctTarget       :: Text
  , ctOriginalCond :: Text
  } deriving (Show)

data CompiledState = CompiledState
  { csName        :: Text
  , csActions     :: CompiledActions
  , csTransitions :: [CompiledTransition]
  , csSubstates   :: [CompiledState]
  , csComposition :: Composition
  , csIsDefault   :: Maybe Bool
  } deriving (Show)

data CompiledModel = CompiledModel
  { cmName        :: Text
  , cmComposition :: Composition
  , cmStates      :: [CompiledState]
  } deriving (Show)

compileModel :: StateflowModel -> Either Text CompiledModel

compileState :: State -> Either Text CompiledState

compileActions :: ActionSet -> Either Text CompiledActions

parseStmtsE :: Text -> Either Text [Stmt]

compileTransition :: Transition -> Either Text CompiledTransition

-- | Поиск состояния в скомпилированном дереве
findCompiledState :: [CompiledState] -> Text -> Maybe CompiledState
