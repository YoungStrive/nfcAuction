const { deployments, upgrades, ethers } = require("hardhat")
//文件打包的模块
const fs = require("fs");
//路径处理模块
const path = require("path");

module.exports = async ({ getNamedAccounts, deployments }) => {
    const { save } = deployments;
    const { deployer } = await getNamedAccounts();
    console.log("部署用户地址：" + deployer);

    //工厂获取合约
    const NftAuction = await ethers.getContractFactory("NftAuction");

    // 通过代理部署可升级合约 第二个是构造参数 第三个是初始化函数名
    const NftAuctionProxy = await upgrades.deployProxy(
        NftAuction, [], { initializer: 'init' }
    );
    //等待合约部署完成
    await NftAuctionProxy.waitForDeployment();
    //代理合约的地址
    const NftAuctionProxyAddress = await NftAuctionProxy.getAddress();

    console.log("代理可升级合约地址：" + NftAuctionProxyAddress);

    //实现的合约的地址
    const ImplAddress = await upgrades.erc1967.getImplementationAddress(NftAuctionProxyAddress);

    console.log("实现合约地址：" + ImplAddress);

    //保存部署的合约信息和地址到文件中
    const filePath = path.resolve(__dirname, "./cache/proxyNftAuction.json");
    fs.writeFileSync(
        filePath,
        JSON.stringify({
            NftAuctionProxyAddress,
            ImplAddress,
            abi: NftAuction.interface.format("json"),
        })
    );

    //保存合约信息到hardhat的部署文件夹中，方便后续使用
    await save('NftAuctionProxy', {
        abi: NftAuction.interface.format("json"),
        address: NftAuctionProxyAddress,
    });


};
module.exports.tags = ['deployNftAuction'];