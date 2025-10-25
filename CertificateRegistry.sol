// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title CertificateRegistry
 * @dev Smart contract for storing and verifying certificate hashes on blockchain
 */
contract CertificateRegistry {
    struct Certificate {
        bytes32 certificateHash;
        uint256 timestamp;
        address issuer;
        bool exists;
    }

    // Mapping from certificate number to certificate data
    mapping(string => Certificate) private certificates;

    // Events
    event CertificateStored(
        string indexed certificateNumber,
        bytes32 certificateHash,
        address indexed issuer,
        uint256 timestamp
    );

    event CertificateRevoked(
        string indexed certificateNumber,
        address indexed revoker,
        uint256 timestamp
    );

    // Owner of the contract
    address public owner;

    // Authorized issuers
    mapping(address => bool) public authorizedIssuers;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }

    modifier onlyAuthorized() {
        require(
            msg.sender == owner || authorizedIssuers[msg.sender],
            "Not authorized to issue certificates"
        );
        _;
    }

    constructor() {
        owner = msg.sender;
        authorizedIssuers[msg.sender] = true;
    }

    /**
     * @dev Add an authorized issuer
     * @param issuer Address of the issuer to authorize
     */
    function addAuthorizedIssuer(address issuer) public onlyOwner {
        authorizedIssuers[issuer] = true;
    }

    /**
     * @dev Remove an authorized issuer
     * @param issuer Address of the issuer to remove
     */
    function removeAuthorizedIssuer(address issuer) public onlyOwner {
        authorizedIssuers[issuer] = false;
    }

    /**
     * @dev Store a certificate hash on the blockchain
     * @param certificateNumber Unique certificate identifier
     * @param certificateHash Hash of the certificate data
     * @return success True if storage was successful
     */
    function storeCertificate(
        string memory certificateNumber,
        bytes32 certificateHash
    ) public onlyAuthorized returns (bool) {
        require(
            !certificates[certificateNumber].exists,
            "Certificate already exists"
        );
        require(certificateHash != bytes32(0), "Invalid certificate hash");

        certificates[certificateNumber] = Certificate({
            certificateHash: certificateHash,
            timestamp: block.timestamp,
            issuer: msg.sender,
            exists: true
        });

        emit CertificateStored(
            certificateNumber,
            certificateHash,
            msg.sender,
            block.timestamp
        );

        return true;
    }

    /**
     * @dev Verify a certificate exists and get its details
     * @param certificateNumber Certificate identifier to verify
     * @return certificateHash Hash stored on blockchain
     * @return timestamp When the certificate was stored
     * @return issuer Address that issued the certificate
     */
    function verifyCertificate(string memory certificateNumber)
        public
        view
        returns (
            bytes32 certificateHash,
            uint256 timestamp,
            address issuer
        )
    {
        Certificate memory cert = certificates[certificateNumber];
        return (cert.certificateHash, cert.timestamp, cert.issuer);
    }

    /**
     * @dev Get certificate hash
     * @param certificateNumber Certificate identifier
     * @return certificateHash Hash stored on blockchain
     */
    function getCertificateHash(string memory certificateNumber)
        public
        view
        returns (bytes32)
    {
        return certificates[certificateNumber].certificateHash;
    }

    /**
     * @dev Check if certificate exists
     * @param certificateNumber Certificate identifier
     * @return exists True if certificate exists
     */
    function certificateExists(string memory certificateNumber)
        public
        view
        returns (bool)
    {
        return certificates[certificateNumber].exists;
    }

    /**
     * @dev Revoke a certificate (mark as invalid)
     * @param certificateNumber Certificate identifier to revoke
     */
    function revokeCertificate(string memory certificateNumber)
        public
        onlyAuthorized
    {
        require(
            certificates[certificateNumber].exists,
            "Certificate does not exist"
        );

        // Set hash to zero to mark as revoked
        certificates[certificateNumber].certificateHash = bytes32(0);

        emit CertificateRevoked(
            certificateNumber,
            msg.sender,
            block.timestamp
        );
    }
}
