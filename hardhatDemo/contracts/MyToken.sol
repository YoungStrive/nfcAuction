// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.26;
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MyToken is ERC20{
    //构造方法 初始化供应量
    constructor(uint256 initialSupply) ERC20("MyToken","YLMTK"){
         _mint(msg.sender, initialSupply);
    }



}