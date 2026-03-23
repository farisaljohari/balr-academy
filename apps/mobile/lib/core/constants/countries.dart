class Country {
  final String code; // ISO 3166-1 alpha-2
  final String name;
  final String flag; // Unicode emoji flag

  const Country({required this.code, required this.name, required this.flag});
}

String countryCodeToFlag(String code) {
  return String.fromCharCodes(
    code.toUpperCase().codeUnits.map((c) => 0x1F1E6 - 0x41 + c),
  );
}

String? countryNameFromCode(String? code) {
  if (code == null) return null;
  final match = countries.where((c) => c.code == code);
  return match.isNotEmpty ? match.first.name : code;
}

String? countryFlagFromCode(String? code) {
  if (code == null) return null;
  final match = countries.where((c) => c.code == code);
  return match.isNotEmpty ? match.first.flag : null;
}

const List<Country> countries = [
  // A
  Country(code: 'AF', name: 'Afghanistan', flag: '🇦🇫'),
  Country(code: 'AL', name: 'Albania', flag: '🇦🇱'),
  Country(code: 'DZ', name: 'Algeria', flag: '🇩🇿'),
  Country(code: 'AS', name: 'American Samoa', flag: '🇦🇸'),
  Country(code: 'AD', name: 'Andorra', flag: '🇦🇩'),
  Country(code: 'AO', name: 'Angola', flag: '🇦🇴'),
  Country(code: 'AI', name: 'Anguilla', flag: '🇦🇮'),
  Country(code: 'AG', name: 'Antigua & Barbuda', flag: '🇦🇬'),
  Country(code: 'AR', name: 'Argentina', flag: '🇦🇷'),
  Country(code: 'AM', name: 'Armenia', flag: '🇦🇲'),
  Country(code: 'AW', name: 'Aruba', flag: '🇦🇼'),
  Country(code: 'AU', name: 'Australia', flag: '🇦🇺'),
  Country(code: 'AT', name: 'Austria', flag: '🇦🇹'),
  Country(code: 'AZ', name: 'Azerbaijan', flag: '🇦🇿'),

  // B
  Country(code: 'BS', name: 'Bahamas', flag: '🇧🇸'),
  Country(code: 'BH', name: 'Bahrain', flag: '🇧🇭'),
  Country(code: 'BD', name: 'Bangladesh', flag: '🇧🇩'),
  Country(code: 'BB', name: 'Barbados', flag: '🇧🇧'),
  Country(code: 'BY', name: 'Belarus', flag: '🇧🇾'),
  Country(code: 'BE', name: 'Belgium', flag: '🇧🇪'),
  Country(code: 'BZ', name: 'Belize', flag: '🇧🇿'),
  Country(code: 'BJ', name: 'Benin', flag: '🇧🇯'),
  Country(code: 'BM', name: 'Bermuda', flag: '🇧🇲'),
  Country(code: 'BT', name: 'Bhutan', flag: '🇧🇹'),
  Country(code: 'BO', name: 'Bolivia', flag: '🇧🇴'),
  Country(code: 'BA', name: 'Bosnia & Herzegovina', flag: '🇧🇦'),
  Country(code: 'BW', name: 'Botswana', flag: '🇧🇼'),
  Country(code: 'BR', name: 'Brazil', flag: '🇧🇷'),
  Country(code: 'BN', name: 'Brunei', flag: '🇧🇳'),
  Country(code: 'BG', name: 'Bulgaria', flag: '🇧🇬'),
  Country(code: 'BF', name: 'Burkina Faso', flag: '🇧🇫'),
  Country(code: 'BI', name: 'Burundi', flag: '🇧🇮'),

  // C
  Country(code: 'KH', name: 'Cambodia', flag: '🇰🇭'),
  Country(code: 'CM', name: 'Cameroon', flag: '🇨🇲'),
  Country(code: 'CA', name: 'Canada', flag: '🇨🇦'),
  Country(code: 'CV', name: 'Cape Verde', flag: '🇨🇻'),
  Country(code: 'KY', name: 'Cayman Islands', flag: '🇰🇾'),
  Country(code: 'CF', name: 'Central African Republic', flag: '🇨🇫'),
  Country(code: 'TD', name: 'Chad', flag: '🇹🇩'),
  Country(code: 'CL', name: 'Chile', flag: '🇨🇱'),
  Country(code: 'CN', name: 'China', flag: '🇨🇳'),
  Country(code: 'CO', name: 'Colombia', flag: '🇨🇴'),
  Country(code: 'KM', name: 'Comoros', flag: '🇰🇲'),
  Country(code: 'CG', name: 'Congo', flag: '🇨🇬'),
  Country(code: 'CD', name: 'Congo (DR)', flag: '🇨🇩'),
  Country(code: 'CK', name: 'Cook Islands', flag: '🇨🇰'),
  Country(code: 'CR', name: 'Costa Rica', flag: '🇨🇷'),
  Country(code: 'HR', name: 'Croatia', flag: '🇭🇷'),
  Country(code: 'CU', name: 'Cuba', flag: '🇨🇺'),
  Country(code: 'CW', name: 'Curacao', flag: '🇨🇼'),
  Country(code: 'CY', name: 'Cyprus', flag: '🇨🇾'),
  Country(code: 'CZ', name: 'Czech Republic', flag: '🇨🇿'),

  // D
  Country(code: 'DK', name: 'Denmark', flag: '🇩🇰'),
  Country(code: 'DJ', name: 'Djibouti', flag: '🇩🇯'),
  Country(code: 'DM', name: 'Dominica', flag: '🇩🇲'),
  Country(code: 'DO', name: 'Dominican Republic', flag: '🇩🇴'),

  // E
  Country(code: 'EC', name: 'Ecuador', flag: '🇪🇨'),
  Country(code: 'EG', name: 'Egypt', flag: '🇪🇬'),
  Country(code: 'SV', name: 'El Salvador', flag: '🇸🇻'),
  Country(code: 'GQ', name: 'Equatorial Guinea', flag: '🇬🇶'),
  Country(code: 'ER', name: 'Eritrea', flag: '🇪🇷'),
  Country(code: 'EE', name: 'Estonia', flag: '🇪🇪'),
  Country(code: 'SZ', name: 'Eswatini', flag: '🇸🇿'),
  Country(code: 'ET', name: 'Ethiopia', flag: '🇪🇹'),

  // F
  Country(code: 'FK', name: 'Falkland Islands', flag: '🇫🇰'),
  Country(code: 'FO', name: 'Faroe Islands', flag: '🇫🇴'),
  Country(code: 'FJ', name: 'Fiji', flag: '🇫🇯'),
  Country(code: 'FI', name: 'Finland', flag: '🇫🇮'),
  Country(code: 'FR', name: 'France', flag: '🇫🇷'),
  Country(code: 'GF', name: 'French Guiana', flag: '🇬🇫'),
  Country(code: 'PF', name: 'French Polynesia', flag: '🇵🇫'),

  // G
  Country(code: 'GA', name: 'Gabon', flag: '🇬🇦'),
  Country(code: 'GM', name: 'Gambia', flag: '🇬🇲'),
  Country(code: 'GE', name: 'Georgia', flag: '🇬🇪'),
  Country(code: 'DE', name: 'Germany', flag: '🇩🇪'),
  Country(code: 'GH', name: 'Ghana', flag: '🇬🇭'),
  Country(code: 'GI', name: 'Gibraltar', flag: '🇬🇮'),
  Country(code: 'GR', name: 'Greece', flag: '🇬🇷'),
  Country(code: 'GL', name: 'Greenland', flag: '🇬🇱'),
  Country(code: 'GD', name: 'Grenada', flag: '🇬🇩'),
  Country(code: 'GP', name: 'Guadeloupe', flag: '🇬🇵'),
  Country(code: 'GU', name: 'Guam', flag: '🇬🇺'),
  Country(code: 'GT', name: 'Guatemala', flag: '🇬🇹'),
  Country(code: 'GG', name: 'Guernsey', flag: '🇬🇬'),
  Country(code: 'GN', name: 'Guinea', flag: '🇬🇳'),
  Country(code: 'GW', name: 'Guinea-Bissau', flag: '🇬🇼'),
  Country(code: 'GY', name: 'Guyana', flag: '🇬🇾'),

  // H
  Country(code: 'HT', name: 'Haiti', flag: '🇭🇹'),
  Country(code: 'HN', name: 'Honduras', flag: '🇭🇳'),
  Country(code: 'HK', name: 'Hong Kong', flag: '🇭🇰'),
  Country(code: 'HU', name: 'Hungary', flag: '🇭🇺'),

  // I
  Country(code: 'IS', name: 'Iceland', flag: '🇮🇸'),
  Country(code: 'IN', name: 'India', flag: '🇮🇳'),
  Country(code: 'ID', name: 'Indonesia', flag: '🇮🇩'),
  Country(code: 'IR', name: 'Iran', flag: '🇮🇷'),
  Country(code: 'IQ', name: 'Iraq', flag: '🇮🇶'),
  Country(code: 'IE', name: 'Ireland', flag: '🇮🇪'),
  Country(code: 'IM', name: 'Isle of Man', flag: '🇮🇲'),
  Country(code: 'IT', name: 'Italy', flag: '🇮🇹'),
  Country(code: 'CI', name: 'Ivory Coast', flag: '🇨🇮'),

  // J
  Country(code: 'JM', name: 'Jamaica', flag: '🇯🇲'),
  Country(code: 'JP', name: 'Japan', flag: '🇯🇵'),
  Country(code: 'JE', name: 'Jersey', flag: '🇯🇪'),
  Country(code: 'JO', name: 'Jordan', flag: '🇯🇴'),

  // K
  Country(code: 'KZ', name: 'Kazakhstan', flag: '🇰🇿'),
  Country(code: 'KE', name: 'Kenya', flag: '🇰🇪'),
  Country(code: 'KI', name: 'Kiribati', flag: '🇰🇮'),
  Country(code: 'XK', name: 'Kosovo', flag: '🇽🇰'),
  Country(code: 'KW', name: 'Kuwait', flag: '🇰🇼'),
  Country(code: 'KG', name: 'Kyrgyzstan', flag: '🇰🇬'),

  // L
  Country(code: 'LA', name: 'Laos', flag: '🇱🇦'),
  Country(code: 'LV', name: 'Latvia', flag: '🇱🇻'),
  Country(code: 'LB', name: 'Lebanon', flag: '🇱🇧'),
  Country(code: 'LS', name: 'Lesotho', flag: '🇱🇸'),
  Country(code: 'LR', name: 'Liberia', flag: '🇱🇷'),
  Country(code: 'LY', name: 'Libya', flag: '🇱🇾'),
  Country(code: 'LI', name: 'Liechtenstein', flag: '🇱🇮'),
  Country(code: 'LT', name: 'Lithuania', flag: '🇱🇹'),
  Country(code: 'LU', name: 'Luxembourg', flag: '🇱🇺'),

  // M
  Country(code: 'MO', name: 'Macao', flag: '🇲🇴'),
  Country(code: 'MG', name: 'Madagascar', flag: '🇲🇬'),
  Country(code: 'MW', name: 'Malawi', flag: '🇲🇼'),
  Country(code: 'MY', name: 'Malaysia', flag: '🇲🇾'),
  Country(code: 'MV', name: 'Maldives', flag: '🇲🇻'),
  Country(code: 'ML', name: 'Mali', flag: '🇲🇱'),
  Country(code: 'MT', name: 'Malta', flag: '🇲🇹'),
  Country(code: 'MH', name: 'Marshall Islands', flag: '🇲🇭'),
  Country(code: 'MQ', name: 'Martinique', flag: '🇲🇶'),
  Country(code: 'MR', name: 'Mauritania', flag: '🇲🇷'),
  Country(code: 'MU', name: 'Mauritius', flag: '🇲🇺'),
  Country(code: 'YT', name: 'Mayotte', flag: '🇾🇹'),
  Country(code: 'MX', name: 'Mexico', flag: '🇲🇽'),
  Country(code: 'FM', name: 'Micronesia', flag: '🇫🇲'),
  Country(code: 'MD', name: 'Moldova', flag: '🇲🇩'),
  Country(code: 'MC', name: 'Monaco', flag: '🇲🇨'),
  Country(code: 'MN', name: 'Mongolia', flag: '🇲🇳'),
  Country(code: 'ME', name: 'Montenegro', flag: '🇲🇪'),
  Country(code: 'MS', name: 'Montserrat', flag: '🇲🇸'),
  Country(code: 'MA', name: 'Morocco', flag: '🇲🇦'),
  Country(code: 'MZ', name: 'Mozambique', flag: '🇲🇿'),
  Country(code: 'MM', name: 'Myanmar', flag: '🇲🇲'),

  // N
  Country(code: 'NA', name: 'Namibia', flag: '🇳🇦'),
  Country(code: 'NR', name: 'Nauru', flag: '🇳🇷'),
  Country(code: 'NP', name: 'Nepal', flag: '🇳🇵'),
  Country(code: 'NL', name: 'Netherlands', flag: '🇳🇱'),
  Country(code: 'NC', name: 'New Caledonia', flag: '🇳🇨'),
  Country(code: 'NZ', name: 'New Zealand', flag: '🇳🇿'),
  Country(code: 'NI', name: 'Nicaragua', flag: '🇳🇮'),
  Country(code: 'NE', name: 'Niger', flag: '🇳🇪'),
  Country(code: 'NG', name: 'Nigeria', flag: '🇳🇬'),
  Country(code: 'NU', name: 'Niue', flag: '🇳🇺'),
  Country(code: 'KP', name: 'North Korea', flag: '🇰🇵'),
  Country(code: 'MK', name: 'North Macedonia', flag: '🇲🇰'),
  Country(code: 'MP', name: 'Northern Mariana Islands', flag: '🇲🇵'),
  Country(code: 'NO', name: 'Norway', flag: '🇳🇴'),

  // O
  Country(code: 'OM', name: 'Oman', flag: '🇴🇲'),

  // P
  Country(code: 'PK', name: 'Pakistan', flag: '🇵🇰'),
  Country(code: 'PW', name: 'Palau', flag: '🇵🇼'),
  Country(code: 'PS', name: 'Palestine', flag: '🇵🇸'),
  Country(code: 'PA', name: 'Panama', flag: '🇵🇦'),
  Country(code: 'PG', name: 'Papua New Guinea', flag: '🇵🇬'),
  Country(code: 'PY', name: 'Paraguay', flag: '🇵🇾'),
  Country(code: 'PE', name: 'Peru', flag: '🇵🇪'),
  Country(code: 'PH', name: 'Philippines', flag: '🇵🇭'),
  Country(code: 'PL', name: 'Poland', flag: '🇵🇱'),
  Country(code: 'PT', name: 'Portugal', flag: '🇵🇹'),
  Country(code: 'PR', name: 'Puerto Rico', flag: '🇵🇷'),

  // Q
  Country(code: 'QA', name: 'Qatar', flag: '🇶🇦'),

  // R
  Country(code: 'RE', name: 'Reunion', flag: '🇷🇪'),
  Country(code: 'RO', name: 'Romania', flag: '🇷🇴'),
  Country(code: 'RU', name: 'Russia', flag: '🇷🇺'),
  Country(code: 'RW', name: 'Rwanda', flag: '🇷🇼'),

  // S
  Country(code: 'BL', name: 'Saint Barthelemy', flag: '🇧🇱'),
  Country(code: 'KN', name: 'Saint Kitts & Nevis', flag: '🇰🇳'),
  Country(code: 'LC', name: 'Saint Lucia', flag: '🇱🇨'),
  Country(code: 'MF', name: 'Saint Martin', flag: '🇲🇫'),
  Country(code: 'VC', name: 'Saint Vincent', flag: '🇻🇨'),
  Country(code: 'WS', name: 'Samoa', flag: '🇼🇸'),
  Country(code: 'SM', name: 'San Marino', flag: '🇸🇲'),
  Country(code: 'ST', name: 'Sao Tome & Principe', flag: '🇸🇹'),
  Country(code: 'SA', name: 'Saudi Arabia', flag: '🇸🇦'),
  Country(code: 'SN', name: 'Senegal', flag: '🇸🇳'),
  Country(code: 'RS', name: 'Serbia', flag: '🇷🇸'),
  Country(code: 'SC', name: 'Seychelles', flag: '🇸🇨'),
  Country(code: 'SL', name: 'Sierra Leone', flag: '🇸🇱'),
  Country(code: 'SG', name: 'Singapore', flag: '🇸🇬'),
  Country(code: 'SX', name: 'Sint Maarten', flag: '🇸🇽'),
  Country(code: 'SK', name: 'Slovakia', flag: '🇸🇰'),
  Country(code: 'SI', name: 'Slovenia', flag: '🇸🇮'),
  Country(code: 'SB', name: 'Solomon Islands', flag: '🇸🇧'),
  Country(code: 'SO', name: 'Somalia', flag: '🇸🇴'),
  Country(code: 'ZA', name: 'South Africa', flag: '🇿🇦'),
  Country(code: 'KR', name: 'South Korea', flag: '🇰🇷'),
  Country(code: 'SS', name: 'South Sudan', flag: '🇸🇸'),
  Country(code: 'ES', name: 'Spain', flag: '🇪🇸'),
  Country(code: 'LK', name: 'Sri Lanka', flag: '🇱🇰'),
  Country(code: 'SD', name: 'Sudan', flag: '🇸🇩'),
  Country(code: 'SR', name: 'Suriname', flag: '🇸🇷'),
  Country(code: 'SE', name: 'Sweden', flag: '🇸🇪'),
  Country(code: 'CH', name: 'Switzerland', flag: '🇨🇭'),
  Country(code: 'SY', name: 'Syria', flag: '🇸🇾'),

  // T
  Country(code: 'TW', name: 'Taiwan', flag: '🇹🇼'),
  Country(code: 'TJ', name: 'Tajikistan', flag: '🇹🇯'),
  Country(code: 'TZ', name: 'Tanzania', flag: '🇹🇿'),
  Country(code: 'TH', name: 'Thailand', flag: '🇹🇭'),
  Country(code: 'TL', name: 'Timor-Leste', flag: '🇹🇱'),
  Country(code: 'TG', name: 'Togo', flag: '🇹🇬'),
  Country(code: 'TO', name: 'Tonga', flag: '🇹🇴'),
  Country(code: 'TT', name: 'Trinidad & Tobago', flag: '🇹🇹'),
  Country(code: 'TN', name: 'Tunisia', flag: '🇹🇳'),
  Country(code: 'TR', name: 'Turkey', flag: '🇹🇷'),
  Country(code: 'TM', name: 'Turkmenistan', flag: '🇹🇲'),
  Country(code: 'TC', name: 'Turks & Caicos Islands', flag: '🇹🇨'),
  Country(code: 'TV', name: 'Tuvalu', flag: '🇹🇻'),

  // U
  Country(code: 'UG', name: 'Uganda', flag: '🇺🇬'),
  Country(code: 'UA', name: 'Ukraine', flag: '🇺🇦'),
  Country(code: 'AE', name: 'United Arab Emirates', flag: '🇦🇪'),
  Country(code: 'GB', name: 'United Kingdom', flag: '🇬🇧'),
  Country(code: 'US', name: 'United States', flag: '🇺🇸'),
  Country(code: 'VI', name: 'US Virgin Islands', flag: '🇻🇮'),
  Country(code: 'UY', name: 'Uruguay', flag: '🇺🇾'),
  Country(code: 'UZ', name: 'Uzbekistan', flag: '🇺🇿'),

  // V
  Country(code: 'VU', name: 'Vanuatu', flag: '🇻🇺'),
  Country(code: 'VA', name: 'Vatican City', flag: '🇻🇦'),
  Country(code: 'VE', name: 'Venezuela', flag: '🇻🇪'),
  Country(code: 'VN', name: 'Vietnam', flag: '🇻🇳'),

  // W
  Country(code: 'WF', name: 'Wallis & Futuna', flag: '🇼🇫'),

  // Y
  Country(code: 'YE', name: 'Yemen', flag: '🇾🇪'),

  // Z
  Country(code: 'ZM', name: 'Zambia', flag: '🇿🇲'),
  Country(code: 'ZW', name: 'Zimbabwe', flag: '🇿🇼'),
];
