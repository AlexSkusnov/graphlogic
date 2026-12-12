{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE DisambiguateRecordFields #-}

module Types where

import Data.Aeson hiding (Value)
import Data.Aeson.Encoding (pairs, pair)
import Data.Aeson.Types (Options(..), defaultOptions, Parser)
import Data.Text (Text)
import qualified Data.Text as T
import Data.Map (Map)
import Data.Maybe (fromMaybe)
import Data.Scientific (floatingOrInteger)
import GHC.Generics

-- --- Состояния и переходы ---
data Composition = And | Or deriving (Show, Eq, Generic)
instance FromJSON Composition where
  parseJSON = withText "Composition" $ \v -> case T.toCaseFold v of
    "and" -> pure And; "or" -> pure Or
    _     -> fail "Expected AND or OR"
instance ToJSON Composition where
  toJSON And = String "AND"; toJSON Or = String "OR"

data ActionSet = ActionSet { entry :: Text, during :: Text, exit :: Text } deriving (Show, Eq, Generic)
instance FromJSON ActionSet
instance ToJSON ActionSet

data Transition = Transition
  { condition :: Text
  , target    :: Text
  , labelPos  :: Maybe Double
  , labelWidth:: Maybe Double
  , labelDx   :: Maybe Double
  , labelDy   :: Maybe Double
  } deriving (Show, Eq, Generic)

transitionOptions :: Options
transitionOptions = defaultOptions
  { fieldLabelModifier = \s -> case s of
      "labelPos"   -> "label_pos"
      "labelWidth" -> "label_width"
      "labelDx"    -> "label_dx"
      "labelDy"    -> "label_dy"
      _            -> s
  , omitNothingFields = True
  }
instance FromJSON Transition where parseJSON = genericParseJSON transitionOptions
instance ToJSON Transition where toJSON = genericToJSON transitionOptions

data State = State
  { name        :: Text
  , is_default  :: Maybe Bool
  , composition :: Composition
  , actions     :: ActionSet
  , transitions :: [Transition]
  , substates   :: [State]
  } deriving (Show, Eq, Generic)

stateJsonOptions :: Options
stateJsonOptions = defaultOptions { omitNothingFields = True }
instance FromJSON State where parseJSON = genericParseJSON defaultOptions
instance ToJSON State where toJSON = genericToJSON stateJsonOptions

data StateflowModel = StateflowModel
  { name        :: Text
  , composition :: Composition
  , states      :: [State]
  } deriving (Show, Eq, Generic)
instance FromJSON StateflowModel
instance ToJSON StateflowModel

data Point = Point
  { px :: Double
  , py :: Double
  , pw :: Maybe Double
  } deriving (Show, Eq, Generic)

instance FromJSON Point where
  parseJSON = withObject "Point" $ \v -> Point
    <$> v .:  "x"
    <*> v .:  "y"
    <*> v .:? "w"

instance ToJSON Point where
  toJSON (Point x y mw) = object $
    [ "x" .= x
    , "y" .= y
    ] ++ maybe [] (\w -> ["w" .= w]) mw

-- --- Переменные ---
data Value = VBool Bool | VInt Integer | VReal Double deriving (Show, Eq, Generic)
instance FromJSON Value where
  parseJSON (Bool b)   = pure (VBool b)
  parseJSON (Number n) = case floatingOrInteger n of
    Right i -> pure (VInt i)
    Left  r -> pure (VReal r)
  parseJSON _ = fail "Value: expected bool or number"
instance ToJSON Value where
  toJSON (VBool b) = Bool b
  toJSON (VInt i)  = Number (fromInteger i)
  toJSON (VReal r) = toJSON r

data IOKind = DI | DO | AI | AO deriving (Show, Eq, Generic)
instance FromJSON IOKind where
  parseJSON = withText "IOKind" $ \v -> case T.toCaseFold v of
    "di" -> pure DI; "do" -> pure DO; "ai" -> pure AI; "ao" -> pure AO
    _    -> fail "IOKind"
instance ToJSON IOKind where
  toJSON DI = String "DI"; toJSON DO = String "DO"; toJSON AI = String "AI"; toJSON AO = String "AO"

data Variable = Variable
  { name      :: Text
  , varType   :: Text
  , initial   :: Maybe Value
  , ioKind    :: Maybe IOKind
  , ioAddress :: Maybe Text
  , comment   :: Maybe Text
  } deriving (Show, Eq, Generic)

variableOptions :: Options
variableOptions = defaultOptions
  { fieldLabelModifier = \s -> case s of
      "varType"   -> "type"
      "ioKind"    -> "io_kind"
      "ioAddress" -> "io_address"
      _           -> s
  , omitNothingFields = True
  }
instance FromJSON Variable where parseJSON = genericParseJSON variableOptions
instance ToJSON Variable where toJSON = genericToJSON variableOptions

-- --- POU ---
data POU = POU
  { name            :: Text
  , kind            :: Text
  , lang            :: Text
  , stateflow_model :: StateflowModel
  , inputs          :: [Variable]
  , in_outs         :: [Variable]
  , outputs         :: [Variable]
  , locals          :: [Variable]
  , layout          :: Maybe (Map Text Point)
  , tableColWidths  :: [Int]
  , varTableColWidths :: [Int]
  } deriving (Show, Eq, Generic)

instance FromJSON POU where
  parseJSON = withObject "POU" $ \v -> POU
    <$> v .:  "name"
    <*> v .:  "kind"
    <*> v .:? "lang" .!= "Stateflow"
    <*> v .:  "stateflow_model"
    <*> v .:? "inputs"  .!= []
    <*> v .:? "in_outs" .!= []
    <*> v .:? "outputs" .!= []
    <*> v .:? "locals"  .!= []
    <*> v .:? "layout"
    <*> v .:? "table_col_widths" .!= []
    <*> v .:? "var_col_widths" .!= []

instance ToJSON POU where
  toJSON (POU n k lng sm i io o l lay tw vtw) = object $
    [ "name" .= n
    , "kind" .= k
    , "lang" .= lng
    , "stateflow_model" .= sm
    , "inputs" .= i
    , "in_outs" .= io
    , "outputs" .= o
    , "locals" .= l
    , "table_col_widths" .= tw
    , "var_col_widths" .= vtw
    ] ++ maybe [] (\x -> ["layout" .= x]) lay

-- ----------------------------
-- I/O Nodes (Modbus TCP)
-- ----------------------------
data IOAccess = AccessR | AccessW | AccessRW
  deriving (Show, Eq, Generic)

instance FromJSON IOAccess where
  parseJSON = withText "IOAccess" $ \v -> case T.toCaseFold v of
    "r"  -> pure AccessR
    "w"  -> pure AccessW
    "rw" -> pure AccessRW
    _    -> fail "IOAccess: expected R, W or RW"

instance ToJSON IOAccess where
  toJSON AccessR  = String "R"
  toJSON AccessW  = String "W"
  toJSON AccessRW = String "RW"

data IORegion = RegCoil | RegDI | RegInputReg | RegHoldingReg
  deriving (Show, Eq, Generic)

instance FromJSON IORegion where
  parseJSON = withText "IORegion" $ \v -> case T.toCaseFold v of
    "coil"      -> pure RegCoil
    "di"        -> pure RegDI
    "inputreg"  -> pure RegInputReg
    "holdingreg" -> pure RegHoldingReg
    _           -> fail "IORegion: expected Coil, DI, InputReg or HoldingReg"

instance ToJSON IORegion where
  toJSON RegCoil       = String "Coil"
  toJSON RegDI         = String "DI"
  toJSON RegInputReg   = String "InputReg"
  toJSON RegHoldingReg = String "HoldingReg"

data IOTreeNode
  = IOFolder { name :: Text, children :: [IOTreeNode] }
  | IOTag { name     :: Text
          , varType  :: Text
          , access   :: IOAccess
          , region   :: IORegion
          , address  :: Int
          }
  deriving (Show, Eq, Generic)

instance FromJSON IOTreeNode where
  parseJSON = withObject "IOTreeNode" $ \v -> do
    kind <- v .: "kind" :: Parser Text
    case T.toCaseFold kind of
      "folder" -> IOFolder <$> v .: "name" <*> v .: "children"
      "tag"    -> IOTag <$> v .: "name" <*> v .: "var_type" <*> v .: "access" <*> v .: "region" <*> v .: "address"
      _        -> fail "IOTreeNode: kind must be 'folder' or 'tag'"

instance ToJSON IOTreeNode where
  toJSON (IOFolder n ch) = object
    [ "kind" .= ("folder" :: Text)
    , "name" .= n
    , "children" .= ch
    ]
  toJSON (IOTag n t a r addr) = object
    [ "kind" .= ("tag" :: Text)
    , "name" .= n
    , "var_type" .= t
    , "access" .= a
    , "region" .= r
    , "address" .= addr
    ]

data IODevice = IODevice
  { name     :: Text
  , slaveId  :: Int
  , children :: [IOTreeNode]
  } deriving (Show, Eq, Generic)

instance FromJSON IODevice where
  parseJSON = genericParseJSON defaultOptions { fieldLabelModifier = \s -> if s == "slaveId" then "slave_id" else s }
instance ToJSON IODevice where
  toJSON = genericToJSON defaultOptions { fieldLabelModifier = \s -> if s == "slaveId" then "slave_id" else s }

data IONode = IONode
  { name    :: Text
  , ip      :: Text
  , port    :: Int
  , pollIntervalMs :: Maybe Int
  , devices :: [IODevice]
  } deriving (Show, Eq, Generic)

instance FromJSON IONode where
  parseJSON = genericParseJSON defaultOptions
    { fieldLabelModifier = \s -> case s of
        "pollIntervalMs" -> "poll_interval_ms"
        _ -> s
    , omitNothingFields = True
    }
instance ToJSON IONode where
  toJSON = genericToJSON defaultOptions
    { fieldLabelModifier = \s -> case s of
        "pollIntervalMs" -> "poll_interval_ms"
        _ -> s
    , omitNothingFields = True
    }

-- --- Проект и Корень ---
data Project = Project
  { name             :: Text
  , pous             :: [POU]
  , global_variables :: [Variable]
  , io_nodes         :: [IONode]
  , globalVarTableColWidths :: [Int]
  } deriving (Show, Eq, Generic)

instance FromJSON Project where
  parseJSON = withObject "Project" $ \v -> Project
    <$> v .:  "name"
    <*> v .:  "pous"
    <*> v .:? "global_variables" .!= []
    <*> v .:? "io_nodes" .!= []      -- <--- Если нет, то пустой список
    <*> v .:? "global_var_col_widths" .!= []

projectOptions :: Options
projectOptions = defaultOptions
  { fieldLabelModifier = \s -> if s == "globalVarTableColWidths" then "global_var_col_widths" else s
  }

instance ToJSON Project where
  toJSON = genericToJSON projectOptions
  toEncoding = genericToEncoding projectOptions

data Root = Root { project :: Project } deriving (Show, Eq, Generic)
instance FromJSON Root where
  parseJSON = genericParseJSON defaultOptions { rejectUnknownFields = False }
instance ToJSON Root where toJSON = genericToJSON defaultOptions