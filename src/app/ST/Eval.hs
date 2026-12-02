{-# LANGUAGE OverloadedStrings #-}

module ST.Eval
  ( RuntimeError(..)
  , Env
  , mkEnv
  , eval
  , evalStmts
  ) where

import Data.List ( find )
import Data.Map.Strict (Map)
import qualified Data.Map.Strict as Map
import qualified Data.Set as Set
import Data.Text (Text)
import qualified Data.Text as T

import ST.Types
import Types (Value(..))

-- | Ошибки времени выполнения (Runtime Errors)
data RuntimeError
  = UndefinedVar Text
  | TypeMismatch Text Value
  | DivByZero
  | ErrorInState Text RuntimeError   -- <--- ДОБАВИТЬ
  | ErrorInPou Text RuntimeError     -- <--- ДОБАВИТЬ
  deriving (Show, Eq)

-- | Окружение: отображение имен переменных в их значения.
-- Ключи хранятся в нижнем регистре (case-insensitive).
type Env = Map Text Value

-- | Создает окружение из списка пар (имя, значение).
-- Имена автоматически приводятся к нижнему регистру.
mkEnv :: [(Text, Value)] -> Env

-- | Приведение чисел к Double
asReal :: Value -> Either RuntimeError Double

-- | Извлечение Bool
asBool :: Value -> Either RuntimeError Bool

-- | Главная функция вычисления выражения
eval :: Env -> Set.Set Text -> Double -> Expr -> Either RuntimeError Value

-- | Выполняет одну команду, возвращая обновленное окружение
evalStmt :: Env -> Set.Set Text -> Double -> Stmt -> Either RuntimeError Env

-- | Выполняет список команд последовательно
evalStmts :: Env -> Set.Set Text -> Double -> [Stmt] -> Either RuntimeError Env
