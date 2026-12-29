// SPDX-License-Identifier: MIT

pragma solidity 0.8.28;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";

contract MarketPlace is Ownable {
    struct Listing {


        address seller;
        address nftAddress;
        uint256 price;
        uint256 tokenId;
    }

    mapping(address nftCollection => mapping(uint256 tokenId => Listing infoNft)) listings;

    constructor() Ownable(msg.sender) {}

    //Buy 
    
    function list (address nftaddress_  , uint256 price_ , uint256 tokenId_) external {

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


    }


    function cancelList(address nftAddress_ , uint256 tokenId ) external {

       address nftowner = IERC721(nftaddress_).ownerOf(tokenId_);

        require( nftowner == msg.sender, "U are not the owner of the NFT");


        delete listing[nftAddress_][tokenId];


    }

    //List Nft
    //Unlist Nft
}
