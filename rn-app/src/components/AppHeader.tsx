import React from 'react';
import { View, Text, StyleSheet, TouchableOpacity } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { useApp } from '../context/AppContext';

export const AppHeader: React.FC<{ title: string; onCartPress?: () => void }> = ({
  title,
  onCartPress,
}) => {
  const { module, branch, cartCount } = useApp();

  return (
    <View style={styles.header}>
      <View>
        <Text style={styles.title}>{title}</Text>
        <Text style={styles.subtitle}>
          {module === 'rest' ? 'Restaurant' : 'Hotel'} • {branch}
        </Text>
      </View>
      <TouchableOpacity style={styles.cartBtn} onPress={onCartPress}>
        <Ionicons name="cart-outline" size={24} color="#fff" />
        {cartCount > 0 && (
          <View style={styles.badge}>
            <Text style={styles.badgeText}>{cartCount}</Text>
          </View>
        )}
      </TouchableOpacity>
    </View>
  );
};

const styles = StyleSheet.create({
  header: {
    backgroundColor: '#1e293b',
    paddingTop: 46,
    paddingBottom: 14,
    paddingHorizontal: 16,
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  title: { color: '#fff', fontSize: 19, fontWeight: '700' },
  subtitle: { color: '#cbd5e1', fontSize: 12, marginTop: 2 },
  cartBtn: { padding: 6, position: 'relative' },
  badge: {
    position: 'absolute',
    right: 0,
    top: 0,
    backgroundColor: '#ef4444',
    borderRadius: 10,
    minWidth: 18,
    height: 18,
    justifyContent: 'center',
    alignItems: 'center',
    paddingHorizontal: 4,
  },
  badgeText: { color: '#fff', fontSize: 10, fontWeight: '700' },
});
