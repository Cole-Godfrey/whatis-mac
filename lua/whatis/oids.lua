-- object ids, which certificates, snmp and ldap use
local M = {}

M.names = [[
1.2.840.113549 rsadsi
1.2.840.113549.1 pkcs
1.2.840.113549.2.2 md2
1.2.840.113549.2.5 md5
1.2.840.113549.3.4 rc4
1.2.840.113549.1.1.1 rsaEncryption
1.2.840.113549.1.1.2 md2WithRSAEncryption
1.2.840.113549.1.1.4 md5WithRSAEncryption
1.2.840.113549.1.5.1 pbeWithMD2AndDES-CBC
1.2.840.113549.1.5.3 pbeWithMD5AndDES-CBC
2.5.4.3 commonName
2.5.4.6 countryName
2.5.4.7 localityName
2.5.4.8 stateOrProvinceName
2.5.4.10 organizationName
2.5.4.11 organizationalUnitName
2.5.8.1.1 rsa
1.2.840.113549.1.7 pkcs7
1.2.840.113549.1.7.1 pkcs7-data
1.2.840.113549.1.7.2 pkcs7-signedData
1.2.840.113549.1.7.3 pkcs7-envelopedData
1.2.840.113549.1.7.4 pkcs7-signedAndEnvelopedData
1.2.840.113549.1.7.5 pkcs7-digestData
1.2.840.113549.1.7.6 pkcs7-encryptedData
1.2.840.113549.1.3 pkcs3
1.2.840.113549.1.3.1 dhKeyAgreement
1.3.6.1.4.1.188.7.1.1.2 idea-cbc
1.2.840.113549.3.2 rc2-cbc
1.3.14.3.2.18 sha
1.2.840.113549.3.7 des-ede3-cbc
1.2.840.113549.1.9 pkcs9
1.2.840.113549.1.9.1 emailAddress
1.2.840.113549.1.9.2 unstructuredName
1.2.840.113549.1.9.3 contentType
1.2.840.113549.1.9.4 messageDigest
1.2.840.113549.1.9.5 signingTime
1.2.840.113549.1.9.6 countersignature
1.2.840.113549.1.9.7 challengePassword
1.2.840.113549.1.9.8 unstructuredAddress
1.2.840.113549.1.9.9 extendedCertificateAttributes
1.3.14.3.2.26 sha1
1.2.840.113549.1.1.5 sha1WithRSAEncryption
1.2.840.113549.1.5.11 pbeWithSHA1AndRC2-CBC
1.2.840.113549.1.5.12 PBKDF2
1.3.14.3.2.27 dsaWithSHA1-old
2.5.29.14 subjectKeyIdentifier
2.5.29.15 keyUsage
2.5.29.16 privateKeyUsagePeriod
2.5.29.17 subjectAltName
2.5.29.18 issuerAltName
2.5.29.19 basicConstraints
2.5.29.20 crlNumber
2.5.29.32 certificatePolicies
2.5.29.35 authorityKeyIdentifier
1.3.6.1.4.1.3029.1.1.2 bf-cbc
2.5.8.3.101 mdc2
2.5.8.3.100 mdc2WithRSA
2.5.4.42 givenName
2.5.4.4 surname
2.5.4.43 initials
2.5.29.31 crlDistributionPoints
2.5.4.5 serialNumber
2.5.4.12 title
2.5.4.13 description
1.2.840.113533.7.66.10 cast5-cbc
1.2.840.113533.7.66.12 pbeWithMD5AndCast5CBC
1.2.840.10040.4.3 dsaWithSHA1
1.3.14.3.2.29 sha1WithRSA
1.2.840.10040.4.1 dsaEncryption
1.3.36.3.2.1 ripemd160
1.3.36.3.3.1.2 ripemd160WithRSA
1.2.840.113549.3.8 rc5-cbc
2.5.29.37 extendedKeyUsage
1.3.6.1.5.5.7 pkix
1.3.6.1.5.5.7.3 id-kp
1.3.6.1.5.5.7.3.1 serverAuth
1.3.6.1.5.5.7.3.2 clientAuth
1.3.6.1.5.5.7.3.3 codeSigning
1.3.6.1.5.5.7.3.4 emailProtection
1.3.6.1.5.5.7.3.8 timeStamping
1.3.6.1.4.1.311.2.1.21 msCodeInd
1.3.6.1.4.1.311.2.1.22 msCodeCom
1.3.6.1.4.1.311.10.3.1 msCTLSign
1.3.6.1.4.1.311.10.3.3 msSGC
1.3.6.1.4.1.311.10.3.4 msEFS
2.5.29.27 deltaCRL
2.5.29.21 CRLReason
2.5.29.24 invalidityDate
1.3.101.1.4.1 SXNetID
1.2.840.113549.1.12.1.1 pbeWithSHA1And128BitRC4
1.2.840.113549.1.12.1.2 pbeWithSHA1And40BitRC4
1.2.840.113549.1.12.1.3 pbeWithSHA1And3-KeyTripleDES-CBC
1.2.840.113549.1.12.1.4 pbeWithSHA1And2-KeyTripleDES-CBC
1.2.840.113549.1.12.1.5 pbeWithSHA1And128BitRC2-CBC
1.2.840.113549.1.12.1.6 pbeWithSHA1And40BitRC2-CBC
1.2.840.113549.1.9.20 friendlyName
1.2.840.113549.1.9.21 localKeyID
1.2.840.113549.1.9.22.1 x509Certificate
1.2.840.113549.1.9.22.2 sdsiCertificate
1.2.840.113549.1.9.23.1 x509Crl
1.2.840.113549.1.5.13 PBES2
1.2.840.113549.1.5.14 PBMAC1
1.2.840.113549.2.7 hmacWithSHA1
1.2.840.113549.1.9.15 SMIME-CAPS
1.2.840.113549.1.5.4 pbeWithMD2AndRC2-CBC
1.2.840.113549.1.5.6 pbeWithMD5AndRC2-CBC
1.2.840.113549.1.5.10 pbeWithSHA1AndDES-CBC
1.3.6.1.4.1.311.2.1.14 szOID_CERT_EXTENSIONS
1.2.840.113549.1.9.14 extReq
2.5.4.41 name
2.5.4.46 dnQualifier
1.3.6.1.5.5.7.1 id-pe
1.3.6.1.5.5.7.48 id-ad
1.3.6.1.5.5.7.1.1 authorityInfoAccess
1.3.6.1.5.5.7.48.1 OCSP
1.3.6.1.5.5.7.48.2 caIssuers
1.3.6.1.5.5.7.3.9 OCSPSigning
1.2.840.10040 X9.57
1.2.840.10040.4 X9cm
1.2.840.113549.1.1 pkcs1
1.2.840.113549.1.5 pkcs5
1.2.840.113549.1.9.16 smime
1.2.840.113549.2.4 md4
1.3.6.1.5.5.7.8 id-on
1.3.6.1.5.5.7.3.5 ipsecEndSystem
1.3.6.1.5.5.7.3.6 ipsecTunnel
1.3.6.1.5.5.7.3.7 ipsecUser
1.3.6.1.5.5.7.8.1 id-on-personalData
1.3.6.1.5.5.7.48.3 ad_timestamping
1.3.6.1.5.5.7.48.4 AD_DVCS
1.3.14.3.2 algorithm
1.3.6.1 iana
1.3.6.1.1 Directory
1.3.6.1.2 Management
1.3.6.1.3 Experimental
1.3.6.1.4 Private
1.3.6.1.5 Security
1.3.6.1.6 SNMPv2
1.3.6.1.4.1 Enterprises
1.3.6.1.4.1.1466.344 dcObject
0.9.2342.19200300.100.1.25 domainComponent
2.5.1.5 selected-attribute-types
2.5.1.5.55 clearance
1.2.840.113549.1.1.3 md4WithRSAEncryption
1.3.6.1.5.5.7.1.11 subjectInfoAccess
2.5.4.72 role
2.5.29.36 policyConstraints
2.5.29.55 targetInformation
2.5.29.56 noRevAvail
1.2.840.10045 ansi-X9-62
1.2.840.10045.1.1 prime-field
1.2.840.10045.2.1 id-ecPublicKey
1.2.840.10045.3.1.1 prime192v1
1.2.840.10045.3.1.7 prime256v1
1.2.840.10045.4.1 ecdsa-with-SHA1
1.3.6.1.4.1.311.17.1 CSPName
2.16.840.1.101.3.4.1.1 aes-128-ecb
2.16.840.1.101.3.4.1.2 aes-128-cbc
2.16.840.1.101.3.4.1.3 aes-128-ofb
2.16.840.1.101.3.4.1.4 aes-128-cfb
2.16.840.1.101.3.4.1.21 aes-192-ecb
2.16.840.1.101.3.4.1.22 aes-192-cbc
2.16.840.1.101.3.4.1.23 aes-192-ofb
2.16.840.1.101.3.4.1.24 aes-192-cfb
2.16.840.1.101.3.4.1.41 aes-256-ecb
2.16.840.1.101.3.4.1.42 aes-256-cbc
2.16.840.1.101.3.4.1.43 aes-256-ofb
2.16.840.1.101.3.4.1.44 aes-256-cfb
2.5.29.23 holdInstructionCode
1.2.840.10040.2.1 holdInstructionNone
1.2.840.10040.2.2 holdInstructionCallIssuer
1.2.840.10040.2.3 holdInstructionReject
0.9.2342.19200300 ucl
0.9.2342.19200300.100 pilot
0.9.2342.19200300.100.1 pilotAttributeType
0.9.2342.19200300.100.10 pilotGroups
0.9.2342.19200300.100.1.1 userId
0.9.2342.19200300.100.1.3 rfc822Mailbox
2.5.4.45 x500UniqueIdentifier
2.5.4.44 generationQualifier
2.5.4.65 pseudonym
1.2.840.113549.3.10 des-cdmf
1.2.840.113549.1.1.6 rsaOAEPEncryptionSET
1.3.6.1.4.1.311.20.2.2 msSmartcardLogin
1.3.6.1.4.1.311.20.2.3 msUPN
2.5.4.9 streetAddress
2.5.4.17 postalCode
1.3.6.1.5.5.7.1.14 proxyCertInfo
2.5.29.30 nameConstraints
1.2.840.113549.1.1.11 sha256WithRSAEncryption
1.2.840.113549.1.1.12 sha384WithRSAEncryption
1.2.840.113549.1.1.13 sha512WithRSAEncryption
1.2.840.113549.1.1.14 sha224WithRSAEncryption
2.16.840.1.101.3.4.2.1 sha256
2.16.840.1.101.3.4.2.2 sha384
2.16.840.1.101.3.4.2.3 sha512
2.16.840.1.101.3.4.2.4 sha224
1.3.132.0.33 secp224r1
1.3.132.0.10 secp256k1
1.3.132.0.34 secp384r1
1.3.132.0.35 secp521r1
2.5.29.32.0 anyPolicy
2.5.29.33 policyMappings
2.5.29.54 inhibitAnyPolicy
2.5.29.9 subjectDirectoryAttributes
2.5.29.28 issuingDistributionPoint
2.5.29.29 certificateIssuer
1.3.6.1.5.5.8.1.1 hmac-md5
1.3.6.1.5.5.8.1.2 hmac-sha1
1.2.840.113533.7.66.13 id-PasswordBasedMAC
1.2.840.113533.7.66.30 id-DHBasedMac
1.3.6.1.5.5.7.48.5 caRepository
2.16.840.1.101.3.4.1.5 id-aes128-wrap
2.16.840.1.101.3.4.1.25 id-aes192-wrap
2.16.840.1.101.3.4.1.45 id-aes256-wrap
1.2.840.10045.4.2 ecdsa-with-Recommended
1.2.840.10045.4.3 ecdsa-with-Specified
1.2.840.10045.4.3.1 ecdsa-with-SHA224
1.2.840.10045.4.3.2 ecdsa-with-SHA256
1.2.840.10045.4.3.3 ecdsa-with-SHA384
1.2.840.10045.4.3.4 ecdsa-with-SHA512
1.2.840.113549.2.6 hmacWithMD5
1.2.840.113549.2.8 hmacWithSHA224
1.2.840.113549.2.9 hmacWithSHA256
1.2.840.113549.2.10 hmacWithSHA384
1.2.840.113549.2.11 hmacWithSHA512
2.16.840.1.101.3.4.3.1 dsa_with_SHA224
2.16.840.1.101.3.4.3.2 dsa_with_SHA256
1.0.10118.3.0.55 whirlpool
1.3.6.1.4.1.311.17.2 LocalKeySet
2.5.29.46 freshestCRL
1.3.6.1.5.5.7.8.3 id-on-permanentIdentifier
2.5.4.14 searchGuide
2.5.4.15 businessCategory
2.5.4.16 postalAddress
2.5.4.18 postOfficeBox
2.5.4.19 physicalDeliveryOfficeName
2.5.4.20 telephoneNumber
2.5.4.21 telexNumber
2.5.4.22 teletexTerminalIdentifier
2.5.4.23 facsimileTelephoneNumber
2.5.4.24 x121Address
2.5.4.25 internationaliSDNNumber
2.5.4.26 registeredAddress
2.5.4.27 destinationIndicator
2.5.4.28 preferredDeliveryMethod
2.5.4.29 presentationAddress
2.5.4.30 supportedApplicationContext
2.5.4.31 member
2.5.4.32 owner
2.5.4.33 roleOccupant
2.5.4.34 seeAlso
2.5.4.35 userPassword
2.5.4.36 userCertificate
2.5.4.37 cACertificate
2.5.4.38 authorityRevocationList
2.5.4.39 certificateRevocationList
2.5.4.40 crossCertificatePair
2.5.4.47 enhancedSearchGuide
2.5.4.48 protocolInformation
2.5.4.49 distinguishedName
2.5.4.50 uniqueMember
2.5.4.51 houseIdentifier
2.5.4.52 supportedAlgorithms
2.5.4.53 deltaRevocationList
2.5.4.54 dmdName
2.16.840.1.101.3.4.1.6 aes-128-gcm
2.16.840.1.101.3.4.1.7 aes-128-ccm
2.16.840.1.101.3.4.1.8 id-aes128-wrap-pad
2.16.840.1.101.3.4.1.26 aes-192-gcm
2.16.840.1.101.3.4.1.27 aes-192-ccm
2.16.840.1.101.3.4.1.28 id-aes192-wrap-pad
2.16.840.1.101.3.4.1.46 aes-256-gcm
2.16.840.1.101.3.4.1.47 aes-256-ccm
2.16.840.1.101.3.4.1.48 id-aes256-wrap-pad
2.5.29.37.0 anyExtendedKeyUsage
1.2.840.113549.1.1.8 mgf1
1.2.840.113549.1.1.10 rsassaPss
1.2.840.113549.1.1.7 rsaesOaep
1.2.840.10046.2.1 dhpublicnumber
1.3.36.3.3.2.8.1.1.1 brainpoolP160r1
1.3.36.3.3.2.8.1.1.3 brainpoolP192r1
1.3.36.3.3.2.8.1.1.5 brainpoolP224r1
1.3.36.3.3.2.8.1.1.7 brainpoolP256r1
1.3.36.3.3.2.8.1.1.9 brainpoolP320r1
1.3.36.3.3.2.8.1.1.11 brainpoolP384r1
1.3.36.3.3.2.8.1.1.13 brainpoolP512r1
1.2.840.113549.1.1.9 pSpecified
1.3.6.1.4.1.11129.2.4.2 ct_precert_scts
1.3.6.1.4.1.11129.2.4.3 ct_precert_poison
1.3.6.1.4.1.11129.2.4.4 ct_precert_signer
1.3.6.1.4.1.11129.2.4.5 ct_cert_scts
1.3.6.1.4.1.311.60.2.1.1 jurisdictionLocalityName
1.3.6.1.4.1.311.60.2.1.2 jurisdictionStateOrProvinceName
1.3.6.1.4.1.311.60.2.1.3 jurisdictionCountryName
1.3.6.1.4.1.11591.4.11 scrypt
1.3.6.1.5.5.7.1.24 tlsfeature
1.3.6.1.5.5.7.3.21 secureShellClient
1.3.6.1.5.5.7.3.22 secureShellServer
1.3.6.1.5.2.3 id-pkinit
1.3.6.1.5.2.3.4 pkInitClientAuth
1.3.6.1.5.2.3.5 pkInitKDC
1.3.101.110 X25519
1.3.101.111 X448
1.3.101.112 ED25519
1.3.101.113 ED448
2.5.4.97 organizationIdentifier
2.5.4.98 countryCode3c
2.5.4.99 countryCode3n
2.5.4.100 dnsName
1.3.36.8.3.3 x509ExtAdmission
2.16.840.1.101.3.4.2.5 sha512-224
2.16.840.1.101.3.4.2.6 sha512-256
2.16.840.1.101.3.4.2.7 sha3-224
2.16.840.1.101.3.4.2.8 sha3-256
2.16.840.1.101.3.4.2.9 sha3-384
2.16.840.1.101.3.4.2.10 sha3-512
2.16.840.1.101.3.4.2.11 shake128
2.16.840.1.101.3.4.2.12 shake256
2.16.840.1.101.3.4.2.13 hmac-sha3-224
2.16.840.1.101.3.4.2.14 hmac-sha3-256
2.16.840.1.101.3.4.2.15 hmac-sha3-384
2.16.840.1.101.3.4.2.16 hmac-sha3-512
2.16.840.1.101.3.4.3.3 dsa_with_SHA384
2.16.840.1.101.3.4.3.4 dsa_with_SHA512
2.16.840.1.101.3.4.3.5 dsa_with_SHA3-224
2.16.840.1.101.3.4.3.6 dsa_with_SHA3-256
2.16.840.1.101.3.4.3.7 dsa_with_SHA3-384
2.16.840.1.101.3.4.3.8 dsa_with_SHA3-512
2.16.840.1.101.3.4.3.9 ecdsa_with_SHA3-224
2.16.840.1.101.3.4.3.10 ecdsa_with_SHA3-256
2.16.840.1.101.3.4.3.11 ecdsa_with_SHA3-384
2.16.840.1.101.3.4.3.12 ecdsa_with_SHA3-512
2.16.840.1.101.3.4.3.13 RSA-SHA3-224
2.16.840.1.101.3.4.3.14 RSA-SHA3-256
2.16.840.1.101.3.4.3.15 RSA-SHA3-384
2.16.840.1.101.3.4.3.16 RSA-SHA3-512
1.2.156.10197 oscca
1.2.156.10197.1 sm-scheme
1.2.156.10197.1.401 sm3
1.2.156.10197.1.504 sm3WithRSAEncryption
1.2.840.113549.1.1.15 sha512-224WithRSAEncryption
1.2.840.113549.1.1.16 sha512-256WithRSAEncryption
1.2.156.10197.1.301 sm2
1.2.840.113549.2.12 hmacWithSHA512-224
1.2.840.113549.2.13 hmacWithSHA512-256
1.0.9797.3.4 gmac
2.16.840.1.101.3.4.2.19 kmac128
2.16.840.1.101.3.4.2.20 kmac256
1.2.156.10197.1.501 SM2-with-SM3
1.3.6.1.5.5.7.8.9 id-on-SmtpUTF8Mailbox
1.3.6.1.5.5.7.8.5 XmppAddr
1.3.6.1.5.5.7.8.7 SRVName
1.3.6.1.5.5.7.8.8 NAIRealm
1.3.6.1.5.5.7.1.28 sbgp-ipAddrBlockv2
1.3.6.1.5.5.7.1.29 sbgp-autonomousSysNumv2
1.3.6.1.5.5.7.48.10 rpkiManifest
1.3.6.1.5.5.7.48.11 signedObject
1.3.6.1.5.5.7.48.13 rpkiNotify
1.2.840.113549.1.9.52 id-aa-CMSAlgorithmProtection
1.2.156.10197.1.401.3.1 hmacWithSM3
2.16.840.1.113894 oracle-organization
2.16.840.1.113894.746875.1.1 oracle-jdk-trustedkeyusage
1.3.6.1.4.1.311.25.2.1 ms-ntds-obj-sid
1.3.6.1.4.1.311.25.2 ms-ntds-sec-ext
1.3.6.1.4.1.311.21.7 ms-cert-templ
1.3.6.1.4.1.311.21.10 ms-app-policies
2.5.29.38 authorityAttributeIdentifier
2.5.29.39 roleSpecCertIdentifier
2.5.29.41 basicAttConstraints
2.5.29.42 delegatedNameConstraints
2.5.29.43 timeSpecification
2.5.29.48 attributeDescriptor
2.5.29.49 userNotice
2.5.29.50 sOAIdentifier
2.5.29.52 acceptableCertPolicies
2.5.29.57 acceptablePrivPolicies
2.5.29.61 indirectIssuer
2.5.29.62 noAssertion
2.5.29.63 aAissuingDistributionPoint
2.5.29.64 issuedOnBehalfOf
2.5.29.65 singleUse
2.5.29.66 groupAC
2.5.29.67 allowedAttributeAssignments
2.5.29.68 attributeMappings
2.5.29.69 holderNameConstraints
2.5.29.70 authorizationValidation
2.5.29.71 protRestrict
2.5.29.72 subjectAltPublicKeyInfo
2.5.29.73 altSignatureAlgorithm
2.5.29.74 altSignatureValue
2.5.29.75 associatedInformation
1.3.6.1.5.5.7.8.4 id-on-hardwareModuleName
1.3.6.1.4.1.45605.1 id-kp-wisun-fan-device
2.23.133.1 tcg-tcpaSpecVersion
2.23.133.3 tcg-protocol
2.23.133.4 tcg-algorithm
2.23.133.5 tcg-platformClass
2.23.133.6 tcg-ce
2.23.133.8 tcg-kp
2.23.133.5.1 tcg-common
2.23.133.5.1.1 tcg-at-platformManufacturerStr
2.23.133.5.1.2 tcg-at-platformManufacturerId
2.23.133.5.1.3 tcg-at-platformConfigUri
2.23.133.5.1.4 tcg-at-platformModel
2.23.133.5.1.5 tcg-at-platformVersion
2.23.133.5.1.6 tcg-at-platformSerial
2.23.133.5.1.7 tcg-at-platformConfiguration
2.23.133.5.1.8 tcg-at-platformIdentifier
2.23.133.5.1.7.1 tcg-at-platformConfiguration-v1
2.23.133.5.1.7.2 tcg-at-platformConfiguration-v2
2.23.133.5.1.7.3 tcg-at-platformConfiguration-v3
2.23.133.5.1.7.4 tcg-at-platformConfigUri-v3
2.23.133.4.1 tcg-algorithm-null
2.23.133.8.1 tcg-kp-EKCertificate
2.23.133.8.2 tcg-kp-PlatformAttributeCertificate
2.23.133.8.3 tcg-kp-AIKCertificate
2.23.133.8.4 tcg-kp-PlatformKeyCertificate
2.23.133.8.5 tcg-kp-DeltaPlatformAttributeCertificate
2.23.133.8.6 tcg-kp-DeltaPlatformKeyCertificate
2.23.133.8.7 tcg-kp-AdditionalPlatformAttributeCertificate
2.23.133.8.8 tcg-kp-AdditionalPlatformKeyCertificate
2.23.133.6.2 tcg-ce-relevantCredentials
2.23.133.6.3 tcg-ce-relevantManifests
2.23.133.6.4 tcg-ce-virtualPlatformAttestationService
2.23.133.6.5 tcg-ce-migrationControllerAttestationService
2.23.133.6.6 tcg-ce-migrationControllerRegistrationService
2.23.133.6.7 tcg-ce-virtualPlatformBackupService
2.23.133.3.1 tcg-prt-tpmIdProtocol
2.16.840.1.101.3.4.4.1 ML-KEM-512
2.16.840.1.101.3.4.4.2 ML-KEM-768
2.16.840.1.101.3.4.4.3 ML-KEM-1024
2.16.840.1.101.3.4.3.17 ML-DSA-44
2.16.840.1.101.3.4.3.18 ML-DSA-65
2.16.840.1.101.3.4.3.19 ML-DSA-87
2.16.840.1.101.3.4.3.20 SLH-DSA-SHA2-128s
2.16.840.1.101.3.4.3.21 SLH-DSA-SHA2-128f
2.16.840.1.101.3.4.3.22 SLH-DSA-SHA2-192s
2.16.840.1.101.3.4.3.23 SLH-DSA-SHA2-192f
2.16.840.1.101.3.4.3.24 SLH-DSA-SHA2-256s
2.16.840.1.101.3.4.3.25 SLH-DSA-SHA2-256f
2.16.840.1.101.3.4.3.26 SLH-DSA-SHAKE-128s
2.16.840.1.101.3.4.3.27 SLH-DSA-SHAKE-128f
2.16.840.1.101.3.4.3.28 SLH-DSA-SHAKE-192s
2.16.840.1.101.3.4.3.29 SLH-DSA-SHAKE-192f
2.16.840.1.101.3.4.3.30 SLH-DSA-SHAKE-256s
2.16.840.1.101.3.4.3.31 SLH-DSA-SHAKE-256f
2.16.840.1.101.3.4.3.32 HASH-ML-DSA-44-WITH-SHA512
2.16.840.1.101.3.4.3.33 HASH-ML-DSA-65-WITH-SHA512
2.16.840.1.101.3.4.3.34 HASH-ML-DSA-87-WITH-SHA512
2.16.840.1.101.3.4.3.35 SLH-DSA-SHA2-128s-WITH-SHA256
2.16.840.1.101.3.4.3.36 SLH-DSA-SHA2-128f-WITH-SHA256
2.16.840.1.101.3.4.3.37 SLH-DSA-SHA2-192s-WITH-SHA512
2.16.840.1.101.3.4.3.38 SLH-DSA-SHA2-192f-WITH-SHA512
2.16.840.1.101.3.4.3.39 SLH-DSA-SHA2-256s-WITH-SHA512
2.16.840.1.101.3.4.3.40 SLH-DSA-SHA2-256f-WITH-SHA512
2.16.840.1.101.3.4.3.41 SLH-DSA-SHAKE-128s-WITH-SHAKE128
2.16.840.1.101.3.4.3.42 SLH-DSA-SHAKE-128f-WITH-SHAKE128
2.16.840.1.101.3.4.3.43 SLH-DSA-SHAKE-192s-WITH-SHAKE256
2.16.840.1.101.3.4.3.44 SLH-DSA-SHAKE-192f-WITH-SHAKE256
2.16.840.1.101.3.4.3.45 SLH-DSA-SHAKE-256s-WITH-SHAKE256
2.16.840.1.101.3.4.3.46 SLH-DSA-SHAKE-256f-WITH-SHAKE256
1.2.840.113549.1.9.16.13 id-smime-ori
1.2.840.113549.1.9.16.13.3 id-smime-ori-kem
1.2.840.113549.1.9.16.1.4 id-smime-ct-TSTInfo
1.2.840.113549.1.9.16.2.12 id-smime-aa-signingCertificate
1.2.840.113549.1.9.16.2.14 id-smime-aa-timeStampToken
1.2.840.113549.1.9.16.2.47 id-smime-aa-signingCertificateV2
1.3.6.1.2.1.1.1 sysDescr
1.3.6.1.2.1.1.2 sysObjectID
1.3.6.1.2.1.1.3 sysUpTime
1.3.6.1.2.1.1.4 sysContact
1.3.6.1.2.1.1.5 sysName
1.3.6.1.2.1.1.6 sysLocation
1.3.6.1.2.1.1.7 sysServices
1.3.6.1.2.1.2.1 ifNumber
1.3.6.1.2.1.2.2.1.1 ifIndex
1.3.6.1.2.1.2.2.1.2 ifDescr
1.3.6.1.2.1.2.2.1.3 ifType
1.3.6.1.2.1.2.2.1.4 ifMtu
1.3.6.1.2.1.2.2.1.5 ifSpeed
1.3.6.1.2.1.2.2.1.6 ifPhysAddress
1.3.6.1.2.1.2.2.1.7 ifAdminStatus
1.3.6.1.2.1.2.2.1.8 ifOperStatus
1.3.6.1.2.1.2.2.1.9 ifLastChange
1.3.6.1.2.1.2.2.1.10 ifInOctets
1.3.6.1.2.1.2.2.1.11 ifInUcastPkts
1.3.6.1.2.1.2.2.1.13 ifInDiscards
1.3.6.1.2.1.2.2.1.14 ifInErrors
1.3.6.1.2.1.2.2.1.16 ifOutOctets
1.3.6.1.2.1.2.2.1.17 ifOutUcastPkts
1.3.6.1.2.1.2.2.1.19 ifOutDiscards
1.3.6.1.2.1.2.2.1.20 ifOutErrors
1.3.6.1.2.1.4.20.1.1 ipAdEntAddr
1.3.6.1.2.1.4.22.1.2 ipNetToMediaPhysAddress
1.3.6.1.2.1.17.4.3.1.2 dot1dTpFdbPort
1.3.6.1.2.1.25.1.1 hrSystemUptime
1.3.6.1.2.1.25.2.2 hrMemorySize
1.3.6.1.2.1.25.2.3.1.3 hrStorageDescr
1.3.6.1.2.1.25.2.3.1.4 hrStorageAllocationUnits
1.3.6.1.2.1.25.2.3.1.5 hrStorageSize
1.3.6.1.2.1.25.2.3.1.6 hrStorageUsed
1.3.6.1.2.1.25.3.3.1.2 hrProcessorLoad
1.3.6.1.2.1.25.4.2.1.2 hrSWRunName
1.3.6.1.2.1.31.1.1.1.1 ifName
1.3.6.1.2.1.31.1.1.1.6 ifHCInOctets
1.3.6.1.2.1.31.1.1.1.10 ifHCOutOctets
1.3.6.1.2.1.31.1.1.1.15 ifHighSpeed
1.3.6.1.2.1.31.1.1.1.18 ifAlias
1.3.6.1.2.1.33 upsMIB
1.3.6.1.2.1.43 printmib
1.3.6.1.2.1.47.1.1.1.1.11 entPhysicalSerialNum
1.3.6.1.2.1.47.1.1.1.1.13 entPhysicalModelName
1.3.6.1.6.3.1.1.4.1 snmpTrapOID
1.3.6.1.6.3.1.1.5.1 coldStart
1.3.6.1.6.3.1.1.5.2 warmStart
1.3.6.1.6.3.1.1.5.3 linkDown
1.3.6.1.6.3.1.1.5.4 linkUp
1.3.6.1.6.3.1.1.5.5 authenticationFailure
1.3.6.1.4.1.2021.4.5 memTotalReal
1.3.6.1.4.1.2021.4.6 memAvailReal
1.3.6.1.4.1.2021.9.1.9 dskPercent
1.3.6.1.4.1.2021.10.1.3 laLoad
1.3.6.1.4.1.2021.11.9 ssCpuUser
1.3.6.1.4.1.2021.11.11 ssCpuIdle
2.23.140.1.1 ev-guidelines
2.23.140.1.2.1 domain-validated
2.23.140.1.2.2 organization-validated
2.23.140.1.2.3 individual-validated
1.3.6.1.4.1.1466.115.121.1.15 directoryString
1.2.840.113556.1.4.803 LDAP_MATCHING_RULE_BIT_AND
1.2.840.113556.1.4.804 LDAP_MATCHING_RULE_BIT_OR
1.2.840.113556.1.4.1941 LDAP_MATCHING_RULE_IN_CHAIN
1.2.840.113556.1.4.319 pagedResultsControl
1.2.840.113556.1.4.417 showDeletedControl
2.16.840.1.113730.3.4.2 manageDsaIT
2.16.840.1.113730.3.4.3 persistentSearch
2.16.840.1.113733.1.7.23.6 symantec-ev-policy
]]

M.words = {
  pkix = 'the standards for certificates on the internet',
  commonName = 'the name, often a domain',
  countryName = 'the country',
  localityName = 'the city',
  stateOrProvinceName = 'the state or region',
  organizationName = 'the company',
  organizationalUnitName = 'the part of the company',
  serialNumber = 'a number for the company or person',
  emailAddress = 'the mail address',
  domainComponent = 'one part of a domain',
  userId = "a user's name",
  subjectAltName = 'the domains and addresses a certificate is good for',
  keyUsage = 'what the key may be used for',
  extendedKeyUsage = 'what the certificate may be used for',
  basicConstraints = 'whether the certificate may sign others',
  subjectKeyIdentifier = 'a hash of the key, to find it',
  authorityKeyIdentifier = 'which key signed the certificate',
  crlDistributionPoints = 'where to ask for certificates that got taken back',
  certificatePolicies = 'the rules it was made by',
  nameConstraints = 'which domains it may sign for',
  authorityInfoAccess = 'where to find the certificate above it and ocsp',
  ct_precert_scts = 'proof that the certificate is in public logs',
  ct_precert_poison = 'marks a certificate that only goes into the logs',
  serverAuth = 'for web servers',
  clientAuth = 'for clients that show who they are',
  codeSigning = 'for signing programs',
  emailProtection = 'for signing and encrypting mail',
  timeStamping = 'for signing the time',
  OCSPSigning = 'for saying whether certificates are still good',
  msSmartcardLogin = 'for signing in to windows',
  ['ms-ntds-sec-ext'] = "ties a certificate to an account's sid, against forged ones",
  tlsfeature = 'the server has to send an ocsp answer along (must-staple)',
  rsaEncryption = 'an rsa key',
  ['id-ecPublicKey'] = 'a key on a curve',
  prime256v1 = 'the curve p-256',
  secp384r1 = 'the curve p-384',
  secp521r1 = 'the curve p-521',
  secp256k1 = "bitcoin's curve",
  X25519 = 'a key exchange',
  ED25519 = 'a signature',
  sha1WithRSAEncryption = 'a signature, too weak today',
  md5WithRSAEncryption = 'a signature, broken',
  ['domain-validated'] = 'only the domain was checked (dv)',
  ['organization-validated'] = 'the company was checked too (ov)',
  ['ev-guidelines'] = 'the company was checked closely (ev)',
  sysDescr = 'what kind of device it is',
  sysObjectID = 'the maker and model, as another oid',
  sysUpTime = 'how long it has been running, in hundredths of a second',
  sysContact = 'who takes care of it',
  sysName = "the device's name",
  sysLocation = 'where the device is',
  ifDescr = 'the name of a network port',
  ifSpeed = 'the speed of a network port in bits per second',
  ifAdminStatus = 'whether a network port is turned on',
  ifOperStatus = 'whether a network port works',
  ifInOctets = 'bytes a network port got, counted with 32 bits',
  ifOutOctets = 'bytes a network port sent, counted with 32 bits',
  ifHCInOctets = 'bytes a network port got, counted with 64 bits',
  ifHCOutOctets = 'bytes a network port sent, counted with 64 bits',
  ifHighSpeed = 'the speed of a network port in megabits per second',
  ifAlias = 'the description somebody gave a network port',
  ifInErrors = 'broken packets a network port got',
  ifOutErrors = "packets a network port couldn't send",
  laLoad = 'the load of the last 1, 5 or 15 minutes',
  hrProcessorLoad = 'how busy a processor was in the last minute',
  LDAP_MATCHING_RULE_BIT_AND = 'all of these bits are set, for userAccountControl',
  LDAP_MATCHING_RULE_BIT_OR = 'any of these bits is set',
  LDAP_MATCHING_RULE_IN_CHAIN = 'groups inside of groups count too',
}

-- the number after 1.3.6.1.4.1
M.companies = {
  [2] = 'ibm', [9] = 'cisco', [11] = 'hp', [23] = 'novell', [42] = 'sun', [171] = 'd-link', [232] = 'compaq, now hpe',
  [311] = 'microsoft', [318] = 'apc', [343] = 'intel', [534] = 'eaton', [674] = 'dell', [1916] = 'extreme networks',
  [1991] = 'foundry, later brocade', [2011] = 'huawei', [2021] = "net-snmp's older numbers", [2435] = 'brother',
  [2604] = 'sophos', [2636] = 'juniper', [3375] = 'f5', [3808] = 'cyberpower', [4203] = 'openldap',
  [4413] = 'broadcom', [4526] = 'netgear', [5951] = 'netscaler', [6027] = 'force10, now dell', [6449] = 'sectigo',
  [6486] = 'alcatel-lucent', [6574] = 'synology', [6876] = 'vmware', [8072] = 'net-snmp', [8741] = 'sonicwall',
  [11129] = 'google', [11863] = 'tp-link', [12356] = 'fortinet', [14179] = 'airespace, now cisco', [14823] = 'aruba',
  [14988] = 'mikrotik', [24681] = 'qnap', [25053] = 'ruckus', [25461] = 'palo alto networks', [25506] = 'h3c',
  [30065] = 'arista', [34380] = 'puppet', [41112] = 'ubiquiti', [41482] = 'yubico', [44947] = "let's encrypt",
  [50536] = 'ixsystems, who make truenas', [57264] = 'sigstore',
}

return M
