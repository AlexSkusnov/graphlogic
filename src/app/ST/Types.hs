{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE OverloadedStrings #-}

module ST.Types where

import Data.Text (Text)

import Types (Value)

-- | Узел выражения (Expression)
data Expr
  = ELit Value
  | EVar Text
  | EField Text Text
  | EBin Op Expr Expr
  | EUn Un Expr
  | EAfter Expr
  | ECall Text [Expr]
  deriving (Show, Eq)

-- | Бинарные операторы
data Op
  = Add | Sub | Mul | Div
  | Eq | Neq | Lt | Gt | Le | Ge
  | And | Or | Xor
  deriving (Show, Eq)

-- | Унарные операторы
data Un
  = Neg | Not
  deriving (Show, Eq)

data CallArg
  = NamedArg Text Expr     -- <--- НОВОЕ: TIMELOW := 0.5
  | PosArg Expr            -- <--- НОВОЕ: позиционный (просто 0.5)
  deriving (Show, Eq)

-- | Узел команды (Statement)
data Stmt
  = SAssign Text Expr
  | SFbCall Text [CallArg]
  | SIf Expr [Stmt] [Stmt]
  | SCase Expr [([Expr], [Stmt])] [Stmt]
  deriving (Show, Eq)
