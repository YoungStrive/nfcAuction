const { ethers, upgrades } = require('hardhat');
//文件打包的模块
const fs = require("fs");
//路径处理模块
const path = require("path");

module.exports = async function ({ getNamedAccounts, deployments }) {
    const { save } = deployments;
    const { deployer } = await getNamedAccounts();

    //配置的文件路径
    const filePath = path.resolve(__dirname, "./cache/proxyNftAuction.json");
    //读取文件内容
    const fileData = fs.readFileSync(filePath, "utf-8");




    //第一个代理地址 第二是实现的地址，第三是abi
    const { NftAuctionProxyAddress, ImplAddress, abi } = JSON.parse(fileData);


    //根据工厂获取升级后的合约
    const nftAuctionV2 = await ethers.getContractFactory("NftAuctionV2");


    //升级代理合约
    const nftAuctionProxyV2 = await upgrades.upgradeProxy(
        NftAuctionProxyAddress,
        nftAuctionV2
    );
    //等待部署成功
    await nftAuctionProxyV2.waitForDeployment();

    const nftAuctionProxyAddressV2 = await nftAuctionProxyV2.getAddress();
    console.log("升级后代理合约地址：" + nftAuctionProxyAddressV2);


    //保存合约信息到hardhat的部署文件夹中，方便后续使用
    await save('NftAuctionProxy2', {
        abi,
        address: nftAuctionProxyAddressV2,
    });

};
module.exports.tags = ['nftAuctionUpgradeV2'];
