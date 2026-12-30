# Farm Animal Health Assistant

An AI assistant that answers farmers' questions about animal health. It is a RAG system built in n8n, with Google Drive, Supabase and Google Gemini.

![A chat about sick cattle](images/chat-cattle.png)

## The problem

Many farmers live far from a vet, and a wrong answer about a sick animal is dangerous. A normal chatbot answers from memory, so it can sound sure and still be wrong.

## The solution

This assistant searches a library of animal health guides first, and then answers only from what it finds. This is called RAG, Retrieval Augmented Generation.

It covers poultry, dogs, cats, cattle, goats, sheep, rabbits and pigs. Its rules tell it to:

- Warn about danger first.
- Ask up to three short questions before it answers, and never guess.
- Give a short answer, and name the guide it used.
- Never give a medicine dose.
- Say so when the guides do not cover something.

```mermaid
flowchart LR
    A[Five guides in Google Drive] --> B[Cut into chunks]
    B --> C[Gemini embeddings]
    C --> D[(Supabase vector database)]
    E["Farmer's question"] --> F[AI Agent]
    F <--> D
    F --> G[Short answer]
```

## What is in this repository

| File | What it is |
| --- | --- |
| [supabase/supabase-setup.sql](supabase/supabase-setup.sql) | The code that creates the vector database |
| [workflows/1-save-the-knowledge.json](workflows/1-save-the-knowledge.json) | Workflow 1: reads the documents and saves them in the database |
| [workflows/2-chat-with-the-ai-agent.json](workflows/2-chat-with-the-ai-agent.json) | Workflow 2: the AI Agent that answers questions |
| [prompts/system-message.md](prompts/system-message.md) | The rules that control how the AI Agent behaves |

## The tools

- **n8n** connects everything.
- **Google Drive** keeps the documents, as Google Docs.
- **Supabase** is the vector database.
- **Google Gemini** makes the embeddings and writes the answers.

## How it works

### Workflow 1: save the knowledge

![Workflow 1](images/workflow-1.png)

1. **Click on Update** starts the workflow.
2. **Delete the old chunk** clears the table, so nothing is saved twice.
3. **Search the files and folders** finds every Google Doc in one Drive folder.
4. **Download file** opens each document.
5. **Supabase Vector Store** saves the chunks and their numbers. The **Default Data Loader** cuts the text into chunks of 1,000 characters with an overlap of 200, and **Embeddings Google Gemini** turns each chunk into 3,072 numbers.

The five guides became 46 chunks.

### Workflow 2: chat with the AI Agent

![Workflow 2](images/workflow-2.png)

1. **When chat message received** gets the farmer's question.
2. **AI Agent** decides what to do and writes the answer with Gemini.
3. **Simple Memory** remembers the last five exchanges.
4. **animal_health_library** searches Supabase and returns the five closest chunks.

## How to set it up

1. **Create the database.** Make a free Supabase project, open the SQL Editor, paste the code from `supabase-setup.sql`, and click Run. You only run it once.
2. **Prepare the guides.** The guides are not in this repository, so use your own. Put them as Google Docs in one Drive folder. Use clear headings and short paragraphs.
3. **Import the workflows.** In n8n, create a new workflow, open the menu with three dots, and choose **Import from file**. Do this for each of the two files.
4. **Add your credentials.** Open each Supabase, Google Drive and Gemini node, and choose your own credential.
5. **Choose your folder.** Open **Search the files and folders**, and pick your folder in the filter.
6. **Run workflow 1.** Then look at the `documents` table in Supabase to see your chunks.
7. **Test workflow 2.** Click **Open chat** and ask a question.

To use this project for another topic, such as a school or a shop, change the documents, the system message, and the name and description of the search tool. Use the same tool name in the system message.

## Problems I solved

| Problem | Fix |
| --- | --- |
| The Google Drive Trigger brought only one document in a test | Use a manual trigger and a search node |
| Error 403 when downloading | The search found the folder, not the files. Pick the folder in the filter, and search for files |
| The search came back empty | Leave the search box empty, because it looks for file names |

## Good to know

- The table and the embedding model must have the same dimensions. This project uses `vector(3072)` for `gemini-embedding-001`.
- Use the same embedding model in both workflows.
- Never share your Supabase secret key. There are no keys in these files.
- The chat page is public once you publish workflow 2, so anyone with the link can use it.

## A test

![A chat about a sick cat](images/chat-cat.png)

The user wrote that a cat was sick and not active. The assistant first warned about an emergency in male cats, and then asked three questions to find the real problem.

## Limits

This is a learning project. The animal health guides have not been checked by a vet, so do not use the assistant in place of one.
