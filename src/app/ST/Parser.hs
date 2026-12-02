{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE LambdaCase #-}

module ST.Parser (parseExpr, parseStmts) where

import Control.Monad.Combinators.Expr
import Data.Void (Void)
import Data.Text (Text)
import qualified Data.Text as T
import Text.Megaparsec
import Text.Megaparsec.Char
import qualified Text.Megaparsec.Char.Lexer as L

import ST.Types
import Types (Value(..))

type Parser = Parsec Void Text

sc :: Parser ()

lexeme :: Parser a -> Parser a

symbol :: Text -> Parser Text

keyword :: Text -> Parser ()

-- Ключевые слова (включая after, чтобы pIdent его отвергал)
keywords :: [Text]

-- Литералы
pBool :: Parser Value

pNumber :: Parser Value

pLit :: Parser Expr

-- Идентификатор
pIdent :: Parser Text

funcNames :: [Text]
funcNames = ["sel", "abs", "min", "max", "limit", "mux", "in"]

pFuncName :: Parser Text

-- Переменная ИЛИ обращение к полю: `blink1` или `blink1.Q`
pVar :: Parser Expr

-- Скобки
pParens :: Parser a -> Parser a

pTerm :: Parser Expr

pOperator :: [[Operator Parser Expr]]

pExpr :: Parser Expr

-- after(expr)
pAfter :: Parser Expr

pCall :: Parser Expr

-- Аргументы вызова
pCallArg :: Parser CallArg

pCallArgs :: Parser [CallArg]

-- Команды
pStmt :: Parser Stmt

pIf :: Parser Stmt

pElse :: Parser [Stmt]

pCase :: Parser Stmt

pCaseBranch :: Parser ([Expr], [Stmt])

pStmts :: Parser [Stmt]

-- Главные функции
parseExpr :: Text -> Either String Expr

parseStmts :: Text -> Either String [Stmt]
