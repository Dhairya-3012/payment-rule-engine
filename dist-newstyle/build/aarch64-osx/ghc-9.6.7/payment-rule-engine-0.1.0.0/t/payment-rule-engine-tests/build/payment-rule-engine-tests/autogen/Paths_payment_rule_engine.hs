{-# LANGUAGE CPP #-}
{-# LANGUAGE NoRebindableSyntax #-}
#if __GLASGOW_HASKELL__ >= 810
{-# OPTIONS_GHC -Wno-prepositive-qualified-module #-}
#endif
{-# OPTIONS_GHC -fno-warn-missing-import-lists #-}
{-# OPTIONS_GHC -w #-}
module Paths_payment_rule_engine (
    version,
    getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir,
    getDataFileName, getSysconfDir
  ) where


import qualified Control.Exception as Exception
import qualified Data.List as List
import Data.Version (Version(..))
import System.Environment (getEnv)
import Prelude


#if defined(VERSION_base)

#if MIN_VERSION_base(4,0,0)
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#else
catchIO :: IO a -> (Exception.Exception -> IO a) -> IO a
#endif

#else
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#endif
catchIO = Exception.catch

version :: Version
version = Version [0,1,0,0] []

getDataFileName :: FilePath -> IO FilePath
getDataFileName name = do
  dir <- getDataDir
  return (dir `joinFileName` name)

getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir, getSysconfDir :: IO FilePath




bindir, libdir, dynlibdir, datadir, libexecdir, sysconfdir :: FilePath
bindir     = "/Users/dhairyasinhparmar/.cabal/bin"
libdir     = "/Users/dhairyasinhparmar/.cabal/lib/aarch64-osx-ghc-9.6.7/payment-rule-engine-0.1.0.0-inplace-payment-rule-engine-tests"
dynlibdir  = "/Users/dhairyasinhparmar/.cabal/lib/aarch64-osx-ghc-9.6.7"
datadir    = "/Users/dhairyasinhparmar/.cabal/share/aarch64-osx-ghc-9.6.7/payment-rule-engine-0.1.0.0"
libexecdir = "/Users/dhairyasinhparmar/.cabal/libexec/aarch64-osx-ghc-9.6.7/payment-rule-engine-0.1.0.0"
sysconfdir = "/Users/dhairyasinhparmar/.cabal/etc"

getBinDir     = catchIO (getEnv "payment_rule_engine_bindir")     (\_ -> return bindir)
getLibDir     = catchIO (getEnv "payment_rule_engine_libdir")     (\_ -> return libdir)
getDynLibDir  = catchIO (getEnv "payment_rule_engine_dynlibdir")  (\_ -> return dynlibdir)
getDataDir    = catchIO (getEnv "payment_rule_engine_datadir")    (\_ -> return datadir)
getLibexecDir = catchIO (getEnv "payment_rule_engine_libexecdir") (\_ -> return libexecdir)
getSysconfDir = catchIO (getEnv "payment_rule_engine_sysconfdir") (\_ -> return sysconfdir)



joinFileName :: String -> String -> FilePath
joinFileName ""  fname = fname
joinFileName "." fname = fname
joinFileName dir ""    = dir
joinFileName dir fname
  | isPathSeparator (List.last dir) = dir ++ fname
  | otherwise                       = dir ++ pathSeparator : fname

pathSeparator :: Char
pathSeparator = '/'

isPathSeparator :: Char -> Bool
isPathSeparator c = c == '/'
