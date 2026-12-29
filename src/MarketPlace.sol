// SPDX-License-Identifier: MIT

pragma solidity 0.8.28;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";


contract MarketPlace is Ownable , ReentrancyGuard {


    event NftListed (address indexed seller , address indexed nftAddress , uint256 price , uint256 tokenId);
    event ListCancelled (address indexed nftAddress , uint256 tokenId , address indexed seller);

    struct Listing {


        address seller;
        address nftAddress;
        uint256 price;
        uint256 tokenId;
    }

    mapping(address nftCollection => mapping(uint256 tokenId => Listing infoNft)) listings;

    constructor() Ownable(msg.sender) {}

    //Buy 
    
    function list (address nftaddress_  , uint256 price_ , uint256 tokenId_) external nonReentrant {

        require (price_ > 0 , "Cantidad de precio insuficiente");
        address nftowner = IERC721(nftaddress_).ownerOf(tokenId_);

        require( nftowner == msg.sender, "U are not the owner of the NFT");



        Listing memory listing_ = Listing ({ //Lo primero que hago  es crear un objeto Listing para que se guarde en el objeto toda la info que le pasamos por parametro 

            seller : msg.sender,
            nftAddress : nftaddress_,
            price : price_,
            tokenId : tokenId_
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

        Listing memory list = listings[tokenNft_][tokenId];


        require (list.price > 0 , "list dont exist");
        require (msg.value == list.price , "Incorrect price");


        delete listings[nftAddress_][tokenId];

        IERC721(tokenNft_).safeTransferFrom(list.seller , msg.sender , list.tokenId);


        (bool succ , ) = list.seller.call{value : msg.value}("");
        require(succ , "The money has problem");

            
    }
}
