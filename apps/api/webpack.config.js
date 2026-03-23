module.exports = (options) => {
  return {
    ...options,
    externals: [
      ...(options.externals || []),
      { canvas: 'commonjs canvas' },
    ],
  };
};
