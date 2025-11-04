
const { ethers } = require("hardhat")

// 创建拍卖合约测试
describe("Create Nft Auction Test", async () => {


    it("创建拍卖验证",async()=>{
        
      //工厂
      const Contract = await ethers.getContractFactory("NftAuction");

      //部署合约 无构造参数
      const nftContract= await Contract.deploy();
      //等待部署完成
      nftContract.waitForDeployment();
      //创建拍卖
      await nftContract.createAuction(
        //持续时长100s
        100*1000,
        //起拍价0.01 ETH
        ethers.parseEther("0.01"),
        //合约地址 0地址
        ethers.ZeroAddress,
        //tokenId 1
        1
      );

      //获取第一件拍卖品的 拍卖信息     
      const auctionInfo = await nftContract.auctions(0);
      console.log(auctionInfo,"=====auctionInfo=====");
        
    })

});
