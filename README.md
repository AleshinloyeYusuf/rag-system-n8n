# RAG system in n8n

![RAG explained and built in n8n](images/thumbnail.png)

This project is a complete RAG system built in n8n. RAG means Retrieval Augmented Generation: the AI searches your own documents first, and then answers from what it finds.

You can build it on anything that has documents, such as a school, a shop or an office. My case study is an animal health assistant for farmers.

## What is in this repository

| File | What it is |
| --- | --- |
| [supabase/supabase-setup.sql](supabase/supabase-setup.sql) | The code that creates the vector database |
| [workflows/1-save-the-knowledge.json](workflows/1-save-the-knowledge.json) | Workflow 1: reads the documents and saves them in the database |
| [workflows/2-chat-with-the-ai-agent.json](workflows/2-chat-with-the-ai-agent.json) | Workflow 2: the AI Agent that answers questions |
| [prompts/system-message.md](prompts/system-message.md) | The rules I gave the AI Agent |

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

My five documents became 46 chunks.

### Workflow 2: chat with the AI Agent

![Workflow 2](images/workflow-2.png)

1. **When chat message received** gets the user's question.
2. **AI Agent** decides what to do and writes the answer with Gemini.
3. **Simple Memory** remembers the last five exchanges.
4. **animal_health_library** searches Supabase and returns the five closest chunks.

## How to set it up

1. **Create the database.** Make a free Supabase project, open the SQL Editor, paste the code from `supabase-setup.sql`, and click Run. You only run it once.
2. **Prepare your documents.** Put your Google Docs in one Drive folder. Use clear headings and short paragraphs.
3. **Import the workflows.** In n8n, create a new workflow, open the menu with three dots, and choose **Import from file**. Do this for each of the two files.
4. **Add your credentials.** Open each Supabase, Google Drive and Gemini node, and choose your own credential.
5. **Choose your folder.** Open **Search the files and folders**, and pick your folder in the filter.
6. **Run workflow 1.** Then look at the `documents` table in Supabase to see your chunks.
7. **Test workflow 2.** Click **Open chat** and ask a question.

To use your own topic, change the documents, the system message, and the name and description of the search tool. Use the same tool name in the system message.

## Problems I met, and how I fixed them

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

![A chat about sick cattle](images/chat-test.png)

The user did not give enough information, so the assistant asked questions and did not guess.

## Limits

This is a learning project. The animal health documents have not been checked by a vet, so do not use the assistant in place of one.
