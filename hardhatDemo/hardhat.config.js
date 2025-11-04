require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config();
/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: "0.8.28",
  //网络配置
  networks:{
    sepolia:{
        url:'https://sepolia.infura.io/v3/c86e9a75d0014bfb8253326238559e95',
        accounts:['7606d69c0af6dba19768c71a84d10c3aad53d47a6fcd874da70cc2952ed8caa0']
    }
  }
};
