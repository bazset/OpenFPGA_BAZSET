# Which boards go in which bitstream. STORE = on-chip ROM bytes needed by the largest board in the group.
BOARDS = ['tc', 'bog', 'mys', 'dog', 'tag', 'mat', 'sso', 'man', 'ren', 'spd', 'vb']
GROUPS = {
    'c6': (['bog', 'mys', 'dog', 'tag', 'mat', 'sso'],        0x32000),
    'c7': (['bog', 'mys', 'dog', 'tag', 'mat', 'sso', 'man'], 0x36000),
    'k3': (['ren', 'spd', 'vb'],                              0x20000),
    'm2': (['man', 'ren'],                                    0x36000),
    's2': (['spd', 'vb'],                                     0x20000),
    'all': (BOARDS,                                           0x36000),
}
VARIANT_BOARD = {1: 'bog', 2: 'mys', 3: 'dog', 4: 'tag', 5: 'mat', 6: 'sso', 7: 'man', 8: 'ren', 9: 'ren', 10: 'spd', 11: 'vb'}
