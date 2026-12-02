---
name: matlab
description: 使用 MATLAB (R2025b) 执行数值计算、脚本运行与无头绘图导出
---
# MATLAB 使用指南

## 1. 运行命令
- **纯数值计算**：
  ```bash
  matlab -batch "run('script.m')"
  ```
- **包含绘图或图片导出**（无头环境必须加 `xvfb-run -a`）：
  ```bash
  xvfb-run -a matlab -batch "run('script.m')"
  ```

## 2. 绘图导出模板
使用隐藏图窗配合 `exportgraphics` 导出：
```matlab
fig = figure('Visible', 'off', 'Position', [100, 100, 800, 500]);
plot(x, y, 'LineWidth', 1.2);
grid on;
exportgraphics(fig, 'output.png', 'Resolution', 150);
close(fig);
```

## 3. 在回复中展示图片
将生成的图片保存后使用 Markdown 引用：
```markdown
![图像说明](output.png)
```
