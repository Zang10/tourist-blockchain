// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * TouristDID (Prototype)
 * - Owner manages a trusted issuer registry
 * - Trusted issuers can anchor credential hashes on-chain
 * - Credentials can be revoked
 * - Verifiers can check validity + revocation + expiry by credentialId + expectedHash
 *
 * NOTE: Consent is handled via wallet signature OFF-CHAIN in the frontend (fast + demo-friendly).
 *       On-chain verifies credential status; frontend verifies tourist approval signature.
 */
contract TouristDID {
    address public owner;

    mapping(address => bool) public trustedIssuer;

    struct Credential {
        address subject;      // tourist wallet address
        address issuer;       // trusted issuer address
        bytes32 hash;         // hash of credential JSON / CID / proof
        uint64 issuedAt;      // unix timestamp
        uint64 expiresAt;     // unix timestamp (0 = no expiry)
        bool revoked;
    }

    // credentialId => Credential
    mapping(bytes32 => Credential) private creds;

    // optional: subject => credentialIds list
    mapping(address => bytes32[]) private subjectCredIds;

    event OwnerChanged(address indexed oldOwner, address indexed newOwner);
    event IssuerTrusted(address indexed issuer, bool trusted);
    event CredentialIssued(bytes32 indexed credId, address indexed subject, address indexed issuer, bytes32 hash, uint64 expiresAt);
    event CredentialRevoked(bytes32 indexed credId, address indexed issuer);
    event CredentialUpdatedHash(bytes32 indexed credId, bytes32 oldHash, bytes32 newHash);

    modifier onlyOwner() {
        require(msg.sender == owner, "ONLY_OWNER");
        _;
    }

    modifier onlyTrustedIssuer() {
        require(trustedIssuer[msg.sender], "ONLY_TRUSTED_ISSUER");
        _;
    }

    constructor() {
        owner = msg.sender;
        trustedIssuer[msg.sender] = true; // owner trusted by default (easy first-run)
        emit IssuerTrusted(msg.sender, true);
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "BAD_OWNER");
        emit OwnerChanged(owner, newOwner);
        owner = newOwner;
    }

    function setTrustedIssuer(address issuer, bool isTrusted) external onlyOwner {
        require(issuer != address(0), "BAD_ISSUER");
        trustedIssuer[issuer] = isTrusted;
        emit IssuerTrusted(issuer, isTrusted);
    }

    /**
     * Issue + anchor a credential hash on-chain.
     * credId should be a deterministic ID (e.g., keccak256 of subject + type + unique salt)
     */
    function issueCredential(
        bytes32 credId,
        address subject,
        bytes32 hash,
        uint64 expiresAt
    ) external onlyTrustedIssuer {
        require(subject != address(0), "BAD_SUBJECT");
        require(hash != bytes32(0), "BAD_HASH");

        Credential storage c = creds[credId];
        require(c.issuer == address(0), "CRED_EXISTS"); // avoid overwrite

        creds[credId] = Credential({
            subject: subject,
            issuer: msg.sender,
            hash: hash,
            issuedAt: uint64(block.timestamp),
            expiresAt: expiresAt,
            revoked: false
        });

        subjectCredIds[subject].push(credId);

        emit CredentialIssued(credId, subject, msg.sender, hash, expiresAt);
    }

    function revokeCredential(bytes32 credId) external onlyTrustedIssuer {
        Credential storage c = creds[credId];
        require(c.issuer != address(0), "CRED_NOT_FOUND");
        require(c.issuer == msg.sender, "NOT_ISSUER_OF_CRED");
        require(!c.revoked, "ALREADY_REVOKED");

        c.revoked = true;
        emit CredentialRevoked(credId, msg.sender);
    }

    /**
     * Optional: issuer can update hash (e.g., new CID) if not revoked.
     */
    function updateCredentialHash(bytes32 credId, bytes32 newHash) external onlyTrustedIssuer {
        require(newHash != bytes32(0), "BAD_HASH");
        Credential storage c = creds[credId];
        require(c.issuer != address(0), "CRED_NOT_FOUND");
        require(c.issuer == msg.sender, "NOT_ISSUER_OF_CRED");
        require(!c.revoked, "REVOKED");

        bytes32 old = c.hash;
        c.hash = newHash;
        emit CredentialUpdatedHash(credId, old, newHash);
    }

    function getCredential(bytes32 credId) external view returns (Credential memory) {
        Credential memory c = creds[credId];
        require(c.issuer != address(0), "CRED_NOT_FOUND");
        return c;
    }

    function getSubjectCredentialIds(address subject) external view returns (bytes32[] memory) {
        return subjectCredIds[subject];
    }

    /**
     * Verifier check: subject+hash must match, and not revoked, and not expired.
     */
    function verifyCredential(bytes32 credId, bytes32 expectedHash)
        external
        view
        returns (bool ok, string memory reason, Credential memory c)
    {
        c = creds[credId];
        if (c.issuer == address(0)) return (false, "NOT_FOUND", c);
        if (!trustedIssuer[c.issuer]) return (false, "ISSUER_NOT_TRUSTED_NOW", c);
        if (c.revoked) return (false, "REVOKED", c);
        if (c.hash != expectedHash) return (false, "HASH_MISMATCH", c);
        if (c.expiresAt != 0 && block.timestamp > c.expiresAt) return (false, "EXPIRED", c);
        return (true, "OK", c);
    }
}