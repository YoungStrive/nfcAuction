const { ethers } = require("hardhat")

describe("Full Auction Test", async () => {


    it("所有的验证",async()=>{
         //部署业务合约 deployNftAuction 是deplou_01_nft_auction.js tag 名称
        await deployments.fixture(['deployNftAuction']);
        
        //获取代理地址 NftAuctionProxy 是是deplou_01_nft_auction.js 保存的合约名称
        const nftAuctionProxy = await deployments.get("NftAuctionProxy");

     })

});