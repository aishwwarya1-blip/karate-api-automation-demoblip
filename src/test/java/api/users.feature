Feature: Users API - nested schema and data-driven checks

  Background:
    * url baseUrl

  @smoke
  Scenario: Validate the nested user schema
    Given path 'users', 1
    When method get
    Then status 200
    And match response ==
      """
      {
        id: '#number',
        name: '#string',
        username: '#string',
        email: '#string',
        address: {
          street: '#string',
          suite: '#string',
          city: '#string',
          zipcode: '#string',
          geo: { lat: '#string', lng: '#string' }
        },
        phone: '#string',
        website: '#string',
        company: { name: '#string', catchPhrase: '#string', bs: '#string' }
      }
      """

  Scenario Outline: Data-driven user lookup for <username>
    Given path 'users', <id>
    When method get
    Then status 200
    And match response.id == <id>
    And match response.username == '<username>'
    And match response.email == '#regex .+@.+\\..+'

    Examples:
      | read('classpath:api/data/users.json') |
