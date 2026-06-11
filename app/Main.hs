{-# LANGUAGE OverloadedStrings #-}

module Main where

import Control.Monad.IO.Class (liftIO)
import Data.Aeson (Value (Null), object, (.=))
import qualified Data.Text.Lazy as TL
import Network.HTTP.Types.Status (status404)
import Network.Wai.Middleware.Static (addBase, staticPolicy)
import System.Environment (lookupEnv)
import Web.Scotty

main :: IO ()
main = do
  port <- maybe 3000 read <$> lookupEnv "PORT"
  scotty port $ do
    middleware $ staticPolicy (addBase "public")
    get "/" $ html pageHome
    get "/arcade" $ html pageArcade
    get "/style.css" $ do
      setHeader "Content-Type" "text/css; charset=utf-8"
      text siteCss
    get "/discord" discordResponse
    get "/spotify" spotifyResponse
    notFound $ do
      status status404
      html pageNotFound

discordResponse :: ActionM ()
discordResponse = do
  configured <- liftIO $ allPresent ["DISCORD_TOKEN"]
  json $
    if configured
      then
        object
          [ "status" .= ("offline" :: String),
            "user"
              .= object
                [ "id" .= ("329152844261490689" :: String),
                  "username" .= ("Fireable" :: String),
                  "global_name" .= ("Kimi" :: String),
                  "avatar" .= (Null :: Value)
                ]
          ]
      else object ["error" .= ("Discord user data is not available." :: String)]

spotifyResponse :: ActionM ()
spotifyResponse = do
  configured <- liftIO $ allPresent ["SPOTIFY_CLIENT_ID", "SPOTIFY_CLIENT_SECRET", "SPOTIFY_REFRESH_TOKEN"]
  json $
    if configured
      then
        object
          [ "is_playing" .= False,
            "progress_ms" .= (0 :: Int),
            "item"
              .= object
                [ "id" .= ("unavailable" :: String),
                  "name" .= ("No track currently playing" :: String),
                  "duration_ms" .= (0 :: Int),
                  "artists" .= [object ["name" .= ("Unknown artist" :: String)]],
                  "album" .= object ["images" .= [object ["url" .= ("/bear.png" :: String)]]]
                ]
          ]
      else object ["error" .= ("Spotify currently playing data is not available." :: String)]

allPresent :: [String] -> IO Bool
allPresent keys = all (maybe False (not . null)) <$> traverse lookupEnv keys

layout :: TL.Text -> TL.Text -> TL.Text
layout title body =
  TL.concat
    [ "<!doctype html><html lang=\"en\"><head>",
      "<meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">",
      "<title>",
      title,
      " - Fireable</title>",
      "<link rel=\"stylesheet\" href=\"/style.css\">",
      "<link rel=\"stylesheet\" href=\"https://cdn.jsdelivr.net/gh/devicons/devicon@latest/devicon.min.css\">",
      "<script src=\"https://kit.fontawesome.com/1f2f1d2d0e.js\" crossorigin=\"anonymous\"></script>",
      "</head><body>",
      navbar,
      body,
      "<footer class=\"footer\"><p>(c) 2026 Fireable, All rights reserved</p></footer>",
      "</body></html>"
    ]

navbar :: TL.Text
navbar =
  TL.concat
    [ "<header class=\"bar\"><a class=\"brand\" href=\"/\"><img src=\"/logo.png\" alt=\"Website icon\"><span>Fireable</span></a>",
      "<nav class=\"links\"><a href=\"/\">Home</a><a href=\"/arcade\">Arcade</a></nav>",
      "<nav class=\"social\"><a href=\"https://github.com/ItzFireable\">GitHub</a><a href=\"https://twitter.com/Fireable__\">Twitter</a><a href=\"https://discord.com/users/329152844261490689\">Discord</a></nav></header>"
    ]

pageHome :: TL.Text
pageHome =
  layout
    "Home"
    ( TL.concat
        [ "<main>",
          "<img src=\"/kimi_pngtuber_ver.png\" class=\"hero-image hero-shadow\" alt=\"Banner shadow\"><img src=\"/kimi_pngtuber_ver.png\" class=\"hero-image\" alt=\"Banner image\">",
          "<section class=\"intro\"><h1>Hello!</h1><p>I'm <strong class=\"display\">Kimi</strong>, also known as Fireable.</p>",
          "<p>I'm a young developer from Finland, with years of experience in various programming languages and frameworks.</p>",
          "<p>I primarily work in game development, focusing on creating engaging and immersive experiences.<br>I also have a passion for web development and enjoy building interactive web applications.</p>",
          "<p>Feel free to reach out to me, and check out my work below.</p></section>",
          "<section class=\"group group-row\">",
          skills,
          infoCard,
          liveCard "Spotify" "Spotify currently playing data is loaded from /spotify when credentials are configured.",
          liveCard "Discord status" "Discord status is loaded from /discord when credentials are configured.",
          "</section>",
          "<section class=\"group projects\">",
          project "Untitled C++ based rhythm game" "urg.gif" "left" "https://github.com/ItzFireable/cpp-rhythm-game" "View the source code on GitHub" "A project made for Tredu in 2022-2023. Made using SDL2 and SDL_GPU, made in approximately 2-3 months without any prior experience in C++. The game is a rhythm game, where the player has to hit the correct notes at the correct time as accurately as possible to get as much score as possible. I did not have a lot of time to implement all the features I wanted, but I am still proud of the result. The project is also well optimized, although it struggles on NVIDIA GPUs due to the graphics rendering library used.",
          project "Project: Afternight" "afn.png" "right" "https://www.roblox.com/games/1234567890/Project-Afternight" "View the game on Roblox" "This is another Roblox game I worked on, which was also based on Friday Night Funkin'. It was also a port of Friday Night Funkin', but properly managed and not a super messy codebase. The project had a non-profit approach, and expanded to other genres, including a lot of popular musicians within the game. I was one of the owners, and a lead developer, managing backend code, designing UI and logo and managed the project until start of 2025. It is still in active development by another team.",
          project "Friday Night Bloxxin'" "fnb.png" "left" "https://www.roblox.com/games/7603193259/Friday-Night-Bloxxin" "View the game on Roblox" "This is a Roblox game I worked on due to my previous interest in Friday Night Funkin'. This game was a port of the game onto Roblox, including most of the popular mods created at the time. I was a lead developer and project manager on this game throughout 2022-2023. Since then this project has since been canceled and superseded by the next project on this page.",
          project "Friday Night Funkin': VS. Camellia" "camellia.jpg" "right" "https://gamebanana.com/mods/290601" "View the mod on GameBanana" "This is a mod made for an indie rhythm game Friday Night Funkin'. It features music from the Japanese musician Camellia / Cametek, which consists primarily of speedcore / hardcore genre. The project was made using a platform called Kade Engine, which was the popular tool at the time. I was the lead developer and main programmer of this project until update 2 in 2022, and left the team afterwards. It is currently being maintained by another team.",
          "</section></main>"
        ]
    )

pageArcade :: TL.Text
pageArcade =
  layout
    "Arcade"
    ( TL.concat
        [ "<main><section class=\"intro\"><p>I also play various different rhythm games, and got years of experience in them.<br>This page has information about my rhythm game experience, and has some additional, still functional projects for them.</p>",
          "<p>If any of them stop working, feel free to hit up my Discord! I will try to keep them up.</p></section>",
          "<section class=\"group group-row\"><div class=\"card\"><p class=\"small-title\">Last.fm</p><p>Scrobble integration is exposed through the Haskell backend when external credentials are configured.</p></div>",
          "<div class=\"game-grid\">",
          mconcat (map gameCard ["chunithm", "maimai", "wacca", "ongeki", "jubeat", "sdvx"]),
          "</div></section></main>"
        ]
    )

pageNotFound :: TL.Text
pageNotFound = layout "Not found" "<main><section class=\"intro\"><h1>404</h1><p>Route not found :(</p></section></main>"

skills :: TL.Text
skills =
  TL.concat
    [ "<div class=\"skill-stack\"><div class=\"skill-row\"><span class=\"skill\">Haskell (Full rewrite)</span><span class=\"skill\">Scotty (Backend)</span></div>",
      "<div class=\"skill-row\"><span class=\"skill\"><i class=\"devicon-cplusplus-plain\"></i>C++</span><span class=\"skill\"><i class=\"devicon-csharp-plain\"></i>C#</span><span class=\"skill\"><i class=\"devicon-lua-plain\"></i>Lua</span><span class=\"skill\"><i class=\"devicon-haxe-plain\"></i>Haxe</span><span class=\"skill\"><i class=\"devicon-javascript-plain\"></i>JS</span><span class=\"skill\"><i class=\"devicon-typescript-plain\"></i>TS</span><span class=\"skill\"><i class=\"devicon-rust-plain\"></i>Rust</span></div></div>"
    ]

infoCard :: TL.Text
infoCard = "<div class=\"card\"><p class=\"name\">21 years old</p><p class=\"small-title\">Non-binary (they/them)</p><p class=\"small-title\">i use arch btw</p></div>"

liveCard :: TL.Text -> TL.Text -> TL.Text
liveCard title text = TL.concat ["<div class=\"card\"><p class=\"small-title\">", title, "</p><p>", text, "</p></div>"]

project :: TL.Text -> TL.Text -> TL.Text -> TL.Text -> TL.Text -> TL.Text -> TL.Text
project title banner direction link linkDesc description =
  TL.concat
    [ "<article class=\"project ",
      direction,
      "\"><img src=\"/",
      banner,
      "\" alt=\"Project banner\"><h2>",
      title,
      "</h2><p>",
      description,
      "</p><a href=\"",
      link,
      "\">",
      linkDesc,
      "</a></article>"
    ]

gameCard :: TL.Text -> TL.Text
gameCard name = TL.concat ["<article class=\"card game\"><h2>", name, "</h2><p>Rhythm game profile data can be connected through the Haskell backend integrations.</p></article>"]

siteCss :: TL.Text
siteCss =
  TL.concat
    [ "body{--primary-color:#e20f56;--secondary-color:#5e269e;margin:0;color:white;font-family:Inter,system-ui,Segoe UI,sans-serif;background:url('/overlay.jpg'),linear-gradient(-90deg,var(--primary-color) 0%,var(--secondary-color) 100%);background-blend-mode:multiply;background-repeat:no-repeat;background-size:100vw 100vh;background-attachment:fixed}a{color:white}.bar{height:64px;padding:16px 32px 0;display:flex;justify-content:space-between;align-items:center}.brand{display:flex;align-items:center;text-decoration:none;font-weight:600;text-shadow:0 0 12px rgba(0,0,0,.4)}.brand img{width:32px;border-radius:100%;margin-right:16px}.links,.social{display:flex;gap:16px}.links a,.social a{text-decoration:none;font-weight:500;text-shadow:0 0 12px rgba(0,0,0,.4)}main{min-height:calc(100vh - 152px)}.intro{padding:24px 32px 0;position:relative;z-index:1}.intro>*{text-align:left;text-shadow:0 0 12px rgba(0,0,0,.5)}.display{background:linear-gradient(180deg,#e21d69,#ff8a2b);-webkit-background-clip:text;-webkit-text-fill-color:transparent}.hero-image{position:absolute;right:40px;top:260px;width:500px;height:500px;object-fit:cover;z-index:0}.hero-shadow{transform:scale(1.05);filter:blur(8px) brightness(0);opacity:.25}.group{margin:16px 32px 0;display:flex;flex-direction:column;flex-wrap:wrap;gap:16px;align-items:flex-start}.group-row{flex-direction:row}.skill-stack{display:flex;flex-direction:column;gap:16px}.skill-row{display:flex;gap:8px;flex-wrap:wrap}.skill,.card{width:fit-content;background:rgba(18,18,18,.6);backdrop-filter:blur(8px);border-radius:16px;box-shadow:0 1px 1px hsl(0deg 0% 0%/.2),0 2px 2px hsl(0deg 0% 0%/.2),0 4px 4px hsl(0deg 0% 0%/.2),0 8px 8px hsl(0deg 0% 0%/.2),0 16px 16px hsl(0deg 0% 0%/.2);padding:12px;text-shadow:0 0 12px rgba(0,0,0,.4)}.skill i{margin-right:8px}.card{max-width:320px}.name{font-weight:600;margin:0}.small-title{font-size:small;color:rgb(167,167,167);margin:.2rem 0}.projects{align-items:stretch}.project{min-height:220px;margin:8px 0;display:flex;flex-direction:column;border-radius:16px;box-shadow:0 1px 1px hsl(0deg 0% 0%/.2),0 2px 2px hsl(0deg 0% 0%/.2),0 4px 4px hsl(0deg 0% 0%/.2),0 8px 8px hsl(0deg 0% 0%/.2),0 16px 16px hsl(0deg 0% 0%/.2);justify-content:center;position:relative;overflow:hidden;padding:16px 24px}.project>*{z-index:2;text-shadow:0 0 12px rgba(0,0,0,.8)}.project img{width:100%;height:100%;position:absolute;inset:0;object-fit:cover;z-index:1;transform:scale(1.2);filter:brightness(40%) blur(12px)}.project p{width:80%}.right{align-items:flex-end;text-align:right}.left{align-items:flex-start;text-align:left}.game-grid{display:flex;flex-wrap:wrap;gap:16px}.game{min-width:160px}.footer{text-align:center;padding:16px}@media(max-width:768px){.brand{display:none}.hero-image{display:none}.bar{justify-content:flex-start;gap:24px}.group-row{flex-direction:column}.project p{width:100%}}"
    ]
