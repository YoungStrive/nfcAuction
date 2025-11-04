
require("@nomicfoundation/hardhat-toolbox");
require("hardhat-deploy");
require("@openzeppelin/hardhat-upgrades");

/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: "0.8.28",
  //账户配置 对应就是账户的下标
  namedAccounts: {
    deployer: 0,
    user1: 1,
    user2: 2
  }
};
