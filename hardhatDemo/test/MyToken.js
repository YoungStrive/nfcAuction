const hre = require("hardhat")
require("dotenv").config()
const { expect} =require("chai")
describe("MyToken Test",async()=>{
    //这个是不能更改的
    const { ethers } = hre;
    // 这个 是可改的
    let initialSupply =10;
    
    let MyTokenContract;

    let account1,account2;

    beforeEach(async()=>{
        //获取账户
       [account1,account2] =await ethers.getSigners();
       console.log(account1,account2,"=====accounts=====");
        
        //工厂
       const myToken = await ethers.getContractFactory("MyToken");
       //部署合约   
       MyTokenContract= await myToken.deploy(initialSupply)
       //等待部署成功
       MyTokenContract.waitForDeployment()
       //合约地址
       const contractAddr= await MyTokenContract.getAddress()
       //地址长度要大于0 
       expect(contractAddr).to.length.greaterThan(0)
    })


    it("验证合约名,币符号,以及单位",async()=>{
        // console.log(process.env.INFURA_API_KEY);
        // console.log(process.env.PRIVATE_KEY);

        const name= await MyTokenContract.name();
        const symbol =await MyTokenContract.symbol();
        const accountBa =await MyTokenContract.ba
        expect(name).to.eq("MyToken");
        expect(symbol).to.eq("YLMTK");

    })

      it("测试转账",async()=>{
    
        //获取到账号一的 余额
        const balanceOfAccount1 = await MyTokenContract.balanceOf(account1);
        console.log("balanceOfAccount1==="+balanceOfAccount1);
        //期待 这个账户的余额 跟这个相等
        expect(balanceOfAccount1).to.equal(initialSupply);
        //账户1 给账户2 转账2个ETH
        await MyTokenContract.transfer(account2,2);
        MyTokenContract.tra

            //获取到账号一的 余额
        const balanceOfAccount2 = await MyTokenContract.balanceOf(account2);
        //获取到账号一的 z转账后的余额
        const balanceOfAfterAccount1 = await MyTokenContract.balanceOf(account1);
        //期待账户1转完 帐后 变成8
        expect(balanceOfAfterAccount1).to.equal(8)
        //期待账户2 变成2 
        expect(balanceOfAccount2).to.equal(2)

        
    })


})