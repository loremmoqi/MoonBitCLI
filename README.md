# MoonBit CLI 任务管理器

这是一个使用 [MoonBit](https://www.moonbitlang.com/) 语言构建的功能完备的命令行待办事项（Todo）应用程序。它演示了 MoonBit 在构建实用工具方面的能力，涵盖了文件 I/O、JSON 序列化/反序列化、结构体与方法定义以及命令行交互等核心概念。

## ✨ 功能特性

-   **添加任务**: 向您的待办事项列表中添加新任务。
-   **查看任务**: 以清晰的格式列出所有任务。
-   **标记完成**: 通过任务 ID 将指定的任务标记为“已完成”。
-   **状态筛选**: 可以分别查看所有“已完成”或“未完成”的任务。
-   **数据持久化**: 所有任务都会自动保存到项目目录下的 `integration_test_tasks.json` 文件中，确保您下次启动应用时数据不会丢失。

## 🔧 环境要求

-   [MoonBit 工具链](https://www.moonbitlang.com/docs/install)

## 🚀 如何开始

1.  **创建项目文件**:
    在您的工作区创建一个新的文件夹（例如 `moonbit-todo-cli`），并在其中放入您的 MoonBit 源代码文件（例如 `main.mbt`）和项目配置文件 `moon.mod.json`。

2.  **构建项目**:
    在项目根目录打开终端，运行以下命令。MoonBit 会自动下载 `moon.mod.json` 中定义的依赖项并编译您的代码。

    ```bash
    moon build
    ```

## 📝 使用方法

本应用通过 `moon run --` 命令与参数进行交互。

### 添加一个新任务

使用 `add` 命令，并在后面跟上用双引号包裹的任务描述。

```bash
# 示例:
moon run -- add "学习 MoonBit 核心库"
moon run -- add "完成 CLI 项目的 README 文件"
```

### 查看所有任务

使用 `list` 命令。

```bash
# 示例:
moon run -- list
```

### 将一个任务标记为完成

使用 `done` 命令，并在后面跟上要完成的任务的 ID。

```bash
# 示例: 将 ID 为 1 的任务标记为完成
moon run -- done 1
```

### 查看所有未完成的任务

使用 `doing` 命令。

```bash
# 示例:
moon run -- doing
```

### 查看所有已完成的任务

使用 `completed` 命令。

```bash
# 示例:
moon run -- completed
```

### 获取帮助信息

运行不带任何有效命令的程序，将会显示帮助菜单。

```bash
moon run
# 或者
moon run -- help
```

## 🛠️ 技术实现

-   **核心逻辑**: 应用围绕 `TodoItem` 结构体构建，该结构体定义了每个任务的属性（id, description, completed）。相关操作（如 `add_tasks`, `del_tasks`）被实现为独立的函数。
-   **数据持久化**: 利用 `moonbitlang/fs` 库进行文件读写。
-   **数据格式**: 任务列表在存储时被序列化为 JSON 格式。应用使用了 `json5` 解析库（或类似的 JSON 库）和自定义的转换函数（`todo_array_to_json` 和 `to_item_from_json`）来在 `Array[TodoItem]` 和 JSON 字符串之间进行转换。
-   **命令行交互**: 通过 `moonbitlang/core/env::args()` 获取用户输入的原始参数，并使用 `match` 语句来解析命令并分派到对应的处理函数。
-   **测试**: 项目包含了完整的单元测试和集成测试（如 `simulates a full user workflow...`），以确保核心功能的正确性和稳定性。

## 💡 未来可扩展方向

-   **编辑任务**: 添加一个 `edit <ID> "<新描述>"` 命令来修改现有任务。
-   **真正删除**: 实现一个 `rm <ID>` 命令，用于从列表中永久删除一个任务，而不仅仅是标记为完成。
-   **美化输出**: 为任务列表添加颜色或表格化输出，提升用户体验。
-   **重构命令行解析**: 使用更高级的命令行解析库（如 `moonbitlang/x/cli_app`）来替代手动解析 `env::args()`，以获得更强大的功能，如自动生成帮助信息、参数类型验证等。
