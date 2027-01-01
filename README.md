<div align="center">

  <h1>Starlight Interface Suite</h1>


[![Stars][badges/stars]][stars]
[![Latest Release][badges/lastrel]][lastrel]
[![Last Modified][badges/lastcom]][lastcom]

[![Discord][badges/disc]][disc]

**Starlight, Simply Better than Others.**  

[stars]: https://github.com/Nebula-Softworks/Starlight-Interface-Suite/stargazers
[lastrel]: https://github.com/Nebula-Softworks/Starlight-Interface-Suite/releases/latest
[lastcom]: https://github.com/Nebula-Softworks/Starlight-Interface-Suite/commits
[disc]: https://dsc.gg/nebulasoftworks
[badges/stars]: https://img.shields.io/github/stars/Nebula-Softworks/Starlight-Interface-Suite?label=Stars&logo=GitHub
[badges/lastrel]: https://img.shields.io/github/v/release/Nebula-Softworks/Starlight-Interface-Suite?include_prereleases&label=Latest%20Release
[badges/lastcom]: https://img.shields.io/github/last-commit/Nebula-Softworks/Starlight-Interface-Suite?label=Last%20Modifed
[badges/disc]: https://img.shields.io/discord/1308635155916783668?&label=Discord

![Image](./assets/Starlight%20Cover%20Image.png?raw=true)

***

## The Pitch
Starlight is an open-sourced, user-centric UI Library Suite designed by Nebula Softworks to be both easy for developers and beautiful for users. Its API is fully typed, so once you learn one component, you can use 99% of the rest without needing to reference the documentation. Being packed with accesible and useful libraries for developers, Starlight will contain almost every function you need for your scripting experience. 

**Current release:** `Gen2 v1.0.0`  

### Why Starlight? 

●  Sexy Design  

●  Reliable  

●  Production Ready  

●  Open Sourced  

●  Batteries Included  

●  Actively Developed  
<!--
>Includes Custom Premium Models, Automatic Translation, Developer Analytics, And Functions to help you develop your script.  -->

## Preview
![Image](./assets/Preview.png?raw=true)
  
  
## Structure Of Starlight
A Rokit project made via modular Luau scripts, compiled for usage by Darklua and Lune.  
Interface generated and drawn with Luau. Prior to the Generation 2 Revamp, Starlight was a singular source file.  
  
  
## Installation and Usage
### Quick start
</div>

```lua
local Starlight = loadstring(game:HttpGet("https://starlight.best/starlight"))()
Starlight:Initialise()

local Window = Starlight:CreateWindow({
  Title = "Starlight Demo",
  Footer = "https://starlight.best",
})

local Main = Window:CreateTab("Main")
local Groupbox = Main:CreateGroupbox({
  Title = "Groupbox",
  Column = Starlight.Enums.GroupboxColumns.Left,
})

local Toggle = Groupbox:CreateToggle({
  Name = "Example Toggle",
  CurrentValue = false,
})
Toggle.OnChecked:Connect(function(v)
  print(v)
end)

```
<div align="center">

Reference the [Starlight Documentation](https://starlight.best) for installation guides and the API Reference.  
> Using Starlight Gen1 before the Revamp? Visit the [Legacy Documentation](https://docs.nebulasoftworks.xyz/starlight).
  

## Contributing
See [CONTRIBUTING.md](/CONTRIBUTING.md) for setup, compiling and pull request guidance. Ensure your code follows the Selene configuration in the repository, and is formatted with Stylua. When ready, make a pull request against `dev`.  
  

## Supporting the Project
If you'd like to help fund and support the project, consider donating via any of the following methods:  
- **Donate Robux to @hunt3rvbl on Roblox**  
- **[Discord Server Boosting](https://dsc.gg/nebulasoftworks)**  
> If you'd like to donate via Crypto, you may DM a Senior Manager in the discord server.  
  
  
## Star History
<p align="center">
 <picture align="center">
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=Nebula-Softworks/Starlight-Interface-Suite&type=date&theme=dark&legend=bottom-right"  align="center" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=Nebula-Softworks/Starlight-Interface-Suite&type=date&legend=bottom-right"  align="center"/>
   <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=Nebula-Softworks/Starlight-Interface-Suite&type=date&legend=bottom-right"  align="center" />
 </picture>
</p>
  
  
## Credits and Attribution
**Nebula Softworks** - Design And Programming  

### Third-party Credits
biggaboy212 - Binder Module used for updating tables  
dawid-scripts - Project Layout   
seaofvoices & Lune - Compiler  
  
### License
This project is licensed under the **Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0)** license.  
https://creativecommons.org/licenses/by-nc/4.0/  
  
   

## Start Now, Use the Greater Library

> Copyright © 2025-2026 Nebula Softworks. All rights reserved.
</div>
