// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.26;
//导入可升级
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";

contract NftAuction is Initializable {
    //定义一个结构体
    struct Auction {
        //卖家
        address seller;
        //最高价者
        address highestBidder;
        //最高价
        uint256 highestBid;
        //起始价
        uint256 startPrice;
        //开始时间
        uint256 startTime;
        //持续时长
        uint256 duration;
        //是否结束
        bool settled;
        //合约地址
        address nftAddress;
        //tokenId
        uint256 tokenId;
       
    }

    //状态变量 一件拍卖物品 对应一个结构体
    mapping(uint256 => Auction) public auctions;

    //下一个拍卖ID
    uint256 private nextAuctionId;

    //管理员
    address private admin;

    function init() public initializer {
        admin = msg.sender;
    }

    /**
     * 创建一个拍卖有两个参数
     * 一是持续多长时间
     * 二是起始价
     * 三是nft 的地址
     * 四是tokenId
     *
     * */
    function createAuction(
        uint256 _duration,
        uint256 _startPrice,
        address _nftAddress,
        uint256 _tokenId
    ) public {
        //不满足才执行 只有管理员才能发起拍卖
        require(msg.sender == admin, "Only admin create auction");
        //持续时长要大于一分钟
        require(_duration > 1000 * 60, "duration must be greater than zero");
        //起始拍卖价 也要大于0
        require(_startPrice > 0, "startPrice must be greater than zero");

        Auction memory auction = Auction({
            seller: msg.sender,
            startPrice: _startPrice,
            duration: _duration,
            //0地址
            highestBidder: address(0),
            startTime: block.timestamp,
            highestBid: 0,
            settled: false,
            nftAddress: _nftAddress,
            tokenId: _tokenId
          
        });
        auctions[nextAuctionId] = auction;
        nextAuctionId++;
    }

    //参与拍卖 报价
    function bidAuction(uint256 _auctionId) external payable {
        Auction storage auction = auctions[_auctionId];
        //拍卖没有结束
        require(
            !auction.settled &&
                block.timestamp < auction.duration + auction.startTime,
            "Auction already ended"
        );
        //报价要高于起始价
        require(
            msg.value > auction.startPrice,
            "Bid must be higher than startPrice"
        );
        //报价要高于当前最高价 刚开始为0
        require(
            msg.value > auction.highestBid,
            "Bid must be higher than highestBid"
        );

        //如果之前有最高价者 要把钱退还给他
        if (auction.highestBidder != address(0)) {
            payable(auction.highestBidder).transfer(auction.highestBid);
        }

        //更新最高价和最高价者
        auction.highestBid = msg.value;
        auction.highestBidder = msg.sender;
    }

    //结束拍卖
    function endAuction(uint256 _auctionId) external {
        Auction storage auction = auctions[_auctionId];
        //拍卖没有结束
        require(!auction.settled, "Auction already ended");
        //拍卖时间到了
        require(
            block.timestamp >= auction.duration + auction.startTime,
            "Auction not yet ended"
        );

        auction.settled = true;

        //如果没有人出价 直接把NFT退还给卖家
        if (auction.highestBidder == address(0)) {
            IERC721(auction.nftAddress).safeTransferFrom(
                address(this),
                auction.seller,
                auction.tokenId
            );
        } else {
            //把NFT转给最高价者
            IERC721(auction.nftAddress).safeTransferFrom(
                address(this),
                auction.highestBidder,
                auction.tokenId
            );
            //把s剩下的钱转给卖家
            payable(address(this)).transfer(address(this).balance);
        }
    }
}
