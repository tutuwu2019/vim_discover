# vim--self--study

[vim--手册01](https://vimdoc.sourceforge.net/htmldoc/options.html)    
[vim--手册02](https://yianwillis.github.io/vimcdoc/doc/usr_toc.html)


## mac book pro 

```shell
brew reinstall --cask font-jetbrains-mono-nerd-font


brew uninstall --cask font-jetbrains-mono-nerd-font
brew install --cask font-jetbrains-mono-nerd-font

```

### 安装字体


> JetBrainsMono Nerd Font Mono

```shell
brew install --cask iterm2

```

## 搜索与匹配

```shell
# 搜索文件名
空格 ff

# 搜索问家里的文本内容

空格 fg 输入关键词

#全局搜索并批量替换

:%s/旧词/新词/g 


```


### 窗口操作

```shell

#  垂直分割
:vsp  

# 左右分割
:vs


# 拆分并打开指定文件
:vsp 文件名

# 切换焦点窗口
ctrl +h/j/k/l



Ctrl+h   切到左边窗口(通常是文件树)
Ctrl+l   切到右边窗口(编辑区)
Ctrl+j   切到下边窗口
Ctrl+k   切到上边窗口


# 调整窗口大小

ctrl + w  然后按 + / - 调整高度  < >  调整宽度

# 让当前窗口占满 ctrl + w  然后 o 只保留当前窗口，关闭其他


关闭当前窗口
:q

ctrl + w  然后按 c

一次性关闭当前窗窗口外的所有窗口

ctrl + w 然后按 o

或者
:only

# 全部退出
:qa

```


### 撤销&回退

```shell

u          撤销上一步操作
u u u      再撤销三步(连按)
Ctrl+r     重做(如果撤销多了想恢复回来)


撤销上一步	u
撤销一大步(整行)	U(不常用,效果和 u 有点绕,一般用 u 就够)
重做(撤销的撤销)	Ctrl+r


查看撤销历史树
:undolist

```



