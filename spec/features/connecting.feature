Feature: Connecting to a server

  @connecting/scram
  Scenario: A password is proved and not said
    Given a server that asks for a proof of the password
    When a program connects with the right password
    Then it is signed in as the user of the address, in the database of the address

  @connecting/wrong-password
  Scenario: A wrong password is refused
    Given a server that asks for a proof of the password
    When a program connects with a wrong password or with none
    Then it learns that the password was the reason

  @connecting/tls
  Scenario: A connection is encrypted unless the address says otherwise
    Given a server with TLS and a certificate that the program trusts
    When a program connects
    Then all that both sides say is encrypted

  @connecting/untrusted
  Scenario: A server that nobody vouches for is not trusted
    Given a server whose certificate is for another name, or from an unknown authority
    When a program connects with TLS
    Then the connection fails before the server learns who connects

  @connecting/no-tls
  Scenario: A server without TLS is left
    Given a server without TLS
    When a program connects with an address that asks for TLS
    Then the connection fails before the server learns who connects

  @connecting/no-plain-password
  Scenario: A password is never said where others can read it
    Given a server that wants the password itself
    When a program connects without TLS
    Then the connection fails and the password was not sent

  @connecting/other-ways
  Scenario: A way to sign in that the driver does not know is named
    Given a server that wants a sign-in that the driver does not know
    When a program connects
    Then it learns which way the server wants

  @connecting/server-proves
  Scenario: A server has to prove that it knows the password as well
    Given a server that lets anybody in after it has asked for a proof
    When a program connects
    Then the connection fails

  @connecting/bad-address
  Scenario: An address that makes no sense is refused
    When a program connects with an address that has an unknown setting or names no user
    Then it learns what is wrong with the address
