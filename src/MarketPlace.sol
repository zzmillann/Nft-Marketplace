// SPDX-License-Identifier: MIT

pragma solidity 0.8.28;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract MarketPlace is Ownable, ReentrancyGuard {
    uint256 public fee; //Es el porcentaje de la comision que luego pondremos a la compra
    uint256 public base; // La base ya que en solidity no se pueden poner numeros decimales ponemos 200/10_000 para un 2%

    event NftListed(address indexed seller, address indexed nftAddress, uint256 price, uint256 tokenId);
    event ListCancelled(address indexed nftAddress, uint256 tokenId, address indexed seller);
    event BuyNft(address indexed buyer, address indexed seller, address indexed nftSelled, uint256 price);
    event FeesWithdrawed(uint256 amountWithdrawed);

    struct Listing {


        address seller; //    Address de quien esta vendiendo el NFT
        address nftAddress; // Address del propio NFT
        uint256 price; // Precio del NFT
        uint256 tokenId; // Id unico del Token
        uint256 fees; // La cantidad de comision en cuanto a el PRECIO , FEE , BASE  en ese momento
    }

    mapping(address nftCollection => mapping(uint256 tokenId => Listing infoNft)) public listings;

    constructor() Ownable(msg.sender) {
        fee = 200; // 200 / 10_000 = 0,2 en decimales primero debemos  multiplicar y luego dividir
        base = 10_000;
    }

    //Buy

    function list(address nftaddress_, uint256 price_, uint256 tokenId_) external nonReentrant {
        require(price_ > 0, "Cantidad de precio insuficiente");
        address nftowner = IERC721(nftaddress_).ownerOf(tokenId_);

        require(nftowner == msg.sender, "U are not the owner of the NFT");

        uint256 feeAplicada = fee; // Copia local, asi no cambiamos la fee de todo el mundo

        if (IERC721(nftaddress_).balanceOf(msg.sender) > 5) {
            // Si tiene 6 o mas NFTs de esta coleccion
            feeAplicada -= 50; // Descuento: 2% -> 1,5%
        }

        Listing memory listing_ = Listing({ //Lo primero que hago  es crear un objeto Listing para que se guarde en el objeto toda la info que le pasamos por parametro
            seller: msg.sender,
            nftAddress: nftaddress_,
            price: price_,
            tokenId: tokenId_,
            fees: price_ * feeAplicada / base
        });

        listings[nftaddress_][tokenId_] = listing_; //Meto al mapping de listados que este listado pertenece al del Nft X con token X para quesea un listado unico

        emit NftListed(msg.sender, nftaddress_, price_, tokenId_);
    }

    function cancelList(address nftAddress_, uint256 tokenId) external nonReentrant {
        Listing memory listcancel = listings[nftAddress_][tokenId]; // Llamo al objeto listing exacto de ese NFT

        require(listcancel.seller == msg.sender, "U are no the provider of this NFT");

        delete listings[nftAddress_][tokenId]; //Busca el NFT exacto y lo elimina , se usa mapping ya que este no es como el array
        // ya que no tiene un orden especifico sino que busca las claves y borra ese exacto

        emit ListCancelled(nftAddress_, tokenId, listcancel.seller);
    }

    function buyNft(address tokenNft_, uint256 tokenId) external payable nonReentrant {
        //Gracias al nonReentrant modificamos que no se pueda ejecutar una funcion varias veces a la vez

        Listing memory list_ = listings[tokenNft_][tokenId];

        require(list_.price > 0, "list dont exist");
        require(msg.value == list_.price, "Incorrect price");

        delete listings[tokenNft_][tokenId]; //1 debido al CEI pattern primero hacemos los efectos es decir borrar el listado de los listings

        IERC721(tokenNft_).safeTransferFrom(list_.seller, msg.sender, list_.tokenId); //Luego hacmos un safetransfer que es muy sencillo ya que internamente el contrato transfiere tokens desde mi
        // address al address del destinatario , y el nft especifico y el safe es como que confirma que hayan llegado con un bool = true

        (bool succ,) = list_.seller.call{value: msg.value - list_.fees}(""); // Esto lo que hace es mandar el ether - fees al vendedor que ha conseguido que le compren el NFT
        require(succ, "The money has problem");

        emit BuyNft(msg.sender, list_.seller, list_.nftAddress, list_.price);
    }

    function withdrawFees(uint256 amountToWithdraw_) external onlyOwner {
        //Esta funcion principalmente sirve para recoger los fees que se han ido acumulando en el balance del
        // contrato para que los puedas coger con la cantidad que quieras

        require(amountToWithdraw_ > 0, "Insuficient amount to withdraw");
        require(amountToWithdraw_ <= address(this).balance, "No hay tanto en el contrato");

        (bool succ,) = msg.sender.call{value: amountToWithdraw_}("");

        require(succ);

        emit FeesWithdrawed(amountToWithdraw_);
    }

    function changeFeeAndBase(uint256 newFee_, uint256 newBase_) internal onlyOwner {
        //Funcion interna para que el Admin del contrato pueda cambiar el valor de los fees y de la base
        //La logica esta hecha para que el porcentaje de la comision dea de un 1% a un maximo de un 5% de comision

        uint256 maximumPorcentage = 5;

        require(newFee_ > 0, "Negative parameter invalid");
        require(newBase_ > 0, "Negative parameter invalid");
        require(newBase_ > newFee_ && newFee_ < newBase_ / maximumPorcentage);

        fee = newFee_;
        base = newBase_;
    }
}
