// SPDX-License-Identifier: MIT

pragma solidity 0.8.28;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";


contract MarketPlace is Ownable , ReentrancyGuard {


    uint256 public fee;
    uint256 public base;

    event NftListed (address indexed seller , address indexed nftAddress , uint256 price , uint256 tokenId);
    event ListCancelled (address indexed nftAddress , uint256 tokenId , address indexed seller);
    event BuyNft (address indexed buyer , address indexed seller  , address indexed NftSelled , uint256 price );
    event FeesWithdrawed (uint256 amountWithdrawed);



    struct Listing {


        address seller;
        address nftAddress;
        uint256 price;
        uint256 tokenId;
        uint256 fees;
    }

    mapping(address nftCollection => mapping(uint256 tokenId => Listing infoNft)) listings;

    constructor() Ownable(msg.sender) {

        fee = 200;
        base = 10_000;
    }

    //Buy 
    
    function list (address nftaddress_  , uint256 price_ , uint256 tokenId_) external nonReentrant {

        require (price_ > 0 , "Cantidad de precio insuficiente");
        address nftowner = IERC721(nftaddress_).ownerOf(tokenId_);

        require( nftowner == msg.sender, "U are not the owner of the NFT");



        Listing memory listing_ = Listing ({ //Lo primero que hago  es crear un objeto Listing para que se guarde en el objeto toda la info que le pasamos por parametro 

            seller : msg.sender,
            nftAddress : nftaddress_,
            price : price_,
            tokenId : tokenId_,
            fees : price_ * fee / base
        });


        listings[nftaddress_][tokenId_] = listing_; //Meto al mapping de listados que este listado pertenece al del Nft X con token X para quesea un listado unico

        emit NftListed(msg.sender, nftaddress_, price_, tokenId_);
    }


    function cancelList(address nftAddress_ , uint256 tokenId ) external nonReentrant {

        Listing memory listcancel = listings[nftAddress_][tokenId];
    
        require (listcancel.seller == msg.sender, "U are no the provider of this NFT");




        delete listings[nftAddress_][tokenId];

        emit ListCancelled(nftAddress_, tokenId, listcancel.seller);

    }

    function buyNft(address tokenNft_ , uint256 tokenId) payable external nonReentrant {

        Listing memory list_ = listings[tokenNft_][tokenId];


        require (list_.price > 0 , "list dont exist");
        require (msg.value == list_.price , "Incorrect price");


        delete listings[tokenNft_][tokenId];

        IERC721(tokenNft_).safeTransferFrom(list_.seller , msg.sender , list_.tokenId);


        (bool succ , ) = list_.seller.call{value : msg.value - list_.fees }("");
        require(succ , "The money has problem");



        emit BuyNft(msg.sender, list_.seller, list_.nftAddress , list_.price);

            
    }




    function withdrawFees (uint256 amountToWithdraw_ ) external onlyOwner {

        require(amountToWithdraw_ > 0 , "Insuficient amount to withdraw");
        require(amountToWithdraw_ <= address(this).balance, "No hay tanto en el contrato");

        (bool succ , ) = msg.sender.call{value : amountToWithdraw_ }("");

        require(succ);


        emit FeesWithdrawed(amountToWithdraw_);


        
    }



    function ChangeFeeAndBase(uint256 newFee_ , uint256 newBase_) internal onlyOnwner {

        require (newFee_ > 0 , "Negative parameter invalid");
        require (newBase_ > 0 , "Negative parameter invalid");
        require (newBase_ >  newFee_ && newFee_ < newBase_ / 10);
        
        fee = newFee_;
        base = newBase_;
    }
}
