
const { ethers, deployments } = require("hardhat")

const { expect } = require("chai")

// 创建拍卖合约测试
describe("Test Upgrade", async () => {


    it("创建合约升级的拍卖验证", async () => {
        //部署业务合约 deployNftAuction 是deplou_01_nft_auction.js tag 名称
        await deployments.fixture(['deployNftAuction']);

        //获取代理地址 NftAuctionProxy 是是deplou_01_nft_auction.js 保存的合约名称
        const nftAuctionProxy = await deployments.get("NftAuctionProxy");

        //获取到 客户端
        const nftAuction = await ethers.getContractAt("NftAuction", nftAuctionProxy.address);

        //创建拍卖
        await nftAuction.createAuction(
            //持续时长100s
            100 * 1000,
            //起拍价0.01 ETH
            ethers.parseEther("0.01"),
            //合约地址 0地址
            ethers.ZeroAddress,
            //tokenId 1
            1
        );
        //获取第一件拍卖品的 拍卖信息     
        const auctionInfo = await nftAuction.auctions(0);
        console.log("升级前拍卖信息===", auctionInfo);


        //部署升级脚本 upgrade_02_nft_auction.js 的 tag 名称
        await deployments.fixture(['nftAuctionUpgradeV2']);


        //获取到升级后的拍卖品
        const auctionUpgrade = await nftAuction.auctions(0);

        //期待合约未升级的开始时间 等于 升级后的合约时间 表明两个合约是同一个合约数据
        expect(auctionInfo.startTime).to.equal(auctionUpgrade.startTime);

        //获取到 升级后的客户端
        const nftAuctionV2 = await ethers.getContractAt("NftAuctionV2", nftAuctionProxy.address);
        const hollerWord = await nftAuctionV2.getHollerWord()        
        // 升级后的合约getHollerWord 的方法返回   Hello Word
        expect(await nftAuctionV2.getHollerWord()).to.equal("Hello Word");
    })

});
