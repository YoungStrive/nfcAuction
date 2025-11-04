// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.26;
//导入可升级
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

import "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

contract NftAuctionV2 is Initializable {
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
        //竞价的的资产类型地址（可能是其它代币如ERC2O BTC 当然默认ETH 0地址）
        address tokenAddress;
    }

    //状态变量 一件拍卖物品 对应一个结构体
    mapping(uint256 => Auction) public auctions;

    //一种币种地址 对应一个 chainlink 价格喂价地址 （如eth=>USD  usdx=>USD ） 币种对应美金
    mapping(address => AggregatorV3Interface) public priceFeed;

    //下一个拍卖ID
    uint256 private nextAuctionId;

    //管理员
    address private admin;

    function init() public initializer {
        admin = msg.sender;
    }

    /**
     * 设置 chainlink 价格喂价地址 _tokenAddress 就是币种的地址
     *  _priceFeedAddress 是对应的 chainlink 价格喂价地址
     * */
    function setPriceETHFeed(
        address _tokenAddress,
        address _priceFeedAddress
    ) public {
        priceFeed[_tokenAddress] = AggregatorV3Interface(_priceFeedAddress);
    }

    //获取 chainlink 价格喂价最新价格 根据币种地址
    function getChainlinkDataFeedLatestAnswer(
        address _tokenAddress
    ) public view returns (int256) {
        AggregatorV3Interface priceETHFeed = priceFeed[_tokenAddress];
        (
            ,
            /* uint80 roundId */
            int256 answer,
            ,
            ,

        ) = /*uint256 startedAt*/
            /*uint256 updatedAt*/
            /*uint80 answeredInRound*/
            priceETHFeed.latestRoundData();
        return answer;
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
            //0地址 默认ETH是本币
            highestBidder: address(0),
            startTime: block.timestamp,
            highestBid: 0,
            settled: false,
            nftAddress: _nftAddress,
            tokenId: _tokenId,
            tokenAddress: address(0)
        });
        auctions[nextAuctionId] = auction;
        nextAuctionId++;
    }

    //参与拍卖 报价 还有一个价格 和 一个资产类型地址 用来区分报价是是ETH 还是其它代币
    function bidAuction(
        uint256 _auctionId,
        uint256 _amount,
        address _tokeAddress
    ) external payable {
        //这个是拍卖品的信息
        Auction storage auction = auctions[_auctionId];
        //拍卖没有结束
        require(
            !auction.settled &&
                block.timestamp < auction.duration + auction.startTime,
            "Auction already ended"
        );
        bool isEth = _tokeAddress == address(0);
        //报价要对应同一种资产类型 统一变成了USD 来比较
        uint payablePrice;
        //如果是ETH 就是 msg.value
        if (isEth) {
            _amount = msg.value;
            payablePrice =
                _amount *
                uint(getChainlinkDataFeedLatestAnswer(address(0)));
        } else {
            //如果是其它代币 就是传入的金额
            payablePrice =
                _amount *
                uint(getChainlinkDataFeedLatestAnswer(_tokeAddress));
        }
        //开始的价格也便成了USD
        uint startPricePrice = auction.startPrice *
            uint(getChainlinkDataFeedLatestAnswer(auction.tokenAddress));

        //最高价 也统一成了USD
        uint highestBidPrice = auction.highestBid *
            uint(getChainlinkDataFeedLatestAnswer(auction.tokenAddress));

        //报价要高于起始价
        //报价要高于起始价
        require(
            payablePrice > startPricePrice,
            "Bid must be higher than startPrice"
        );
        //报价要高于当前最高价 刚开始为0
        require(
            payablePrice > highestBidPrice,
            "Bid must be higher than highestBid"
        );
        //如果是eth 有最高价者 要把钱退还给他
        if (isEth) {
            if (auction.highestBidder != address(0)) {
                payable(auction.highestBidder).transfer(auction.highestBid);
            }
        }else{
            //erc20
            if (auction.highestBidder != address(0)) {
                ERC20(auction.tokenAddress).transfer(
                    auction.highestBidder,
                    auction.highestBid
                );
            }
        }

        //更新最高价和最高价者
        auction.highestBid = _amount;
        auction.tokenAddress = _tokeAddress;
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
            //把交易的钱转给卖家
            payable(auction.seller).transfer(address(this).balance);
        }
    }
}
